# Road to GOLD 404

## Alpha 0.9.1 · Vespre

Base recuperable `79a6d7108135b7149d978a33455fcbfe66a49fae`. [411 comprobaciones](premium-godot/QA-VESPRE.txt) en Godot 4.8. Se incorporan texturas CC0, 92 escaparates decorativos, articulaciones de peatones, salpicadero 3D compartido con limpiaparabrisas y deformación de las cinco carrocerías GLB según el desgaste registrado. Hay iluminación de crepúsculo y brillos sobre el pavimento mojado.

El [recorrido automático](qa/journey-vespre.txt) completó 45 capítulos en 4613,9 segundos simulados y la [prueba de estabilidad](qa/endurance-vespre.txt) terminó con cuatro nodos adicionales dentro del margen de diez. Ambos corresponden a la revisión `5ed3c506723787263b0cb5cc3c4c8d34c41e322a`, previa al ajuste de los instrumentos y de la malla de peatones.

Pendientes los habitáculos específicos por modelo, las normales tras deformación, las pruebas con GPU física y la duración de la campaña con jugadores.

## Historial · Alpha 0.9 · Mediterrani

Base de recuperación `73ecd85db1acca748aef616d38db9bb8dfc04c63`. [397 pruebas](premium-godot/QA-ALPHA-0.9.txt) en Godot 4.8. Cinco carrocerías GLB originales, chaqueta con pesos de piel, vegetación, teja, forja, jardineras, horizonte y detalles de cinco edificios. Los modelos estilizados no son réplicas arquitectónicas. [Encuadres de referencia](qa/ecos-before.jpg) de la versión anterior.

El [recorrido automático](qa/journey-mediterrani.txt) completó 45 capítulos en 4613,9 segundos simulados y la [prueba de estabilidad](qa/stress-mediterrani.txt) terminó con el mismo número de nodos con el que empezó. Ambos corresponden a la revisión `3d450800a64ca088eb0b2e56469c6cd40ea17577`, previa a la indexación de geometría y los ajustes de distancia. La primera medición en llvmpipe quedó entre 3,7 y 6,2 FPS. Consulta la medición posterior en el artefacto measurements de la PR 17.

Siguen pendientes las pruebas de rendimiento en GPU física de Windows, Linux, móviles y Steam Deck, la evaluación humana de la campaña y la mejora de los personajes secundarios. Los perfiles gráficos no garantizan una tasa de imágenes determinada.

## Historial · Alpha 0.8 · Ecos

Punto de recuperación de Congost en dbbc60299db031daf275b78fb3aff7883ed7a4a5. El registro de [385 comprobaciones de Godot](premium-godot/QA-ECOS.txt) incluye perfiles de versiones anteriores, integridad de las recompensas y daños direccionales.

- **Arte**. El personaje y los interlocutores principales usan una malla facial con perfiles, iris, párpados animados mediante escala, movimiento de boca, gafas y peinados. Se añaden cornisas, ménsulas, dinteles y balcones cerca del Passeig. La estética continúa siendo estilizada. Faltan el detalle realista, más variedad de cuerpos y animación facial sincronizada con voz.
- **Interiores**. Los 35 locales se instancian por separado. Tienen su propio suelo, paredes, cuerpos de colisión, iluminación y mobiliario. Comparten once familias de decoración y se descarga el interior al salir. No hay transición continua entre calle e interior.
- **Mecánica**. Daños por componentes en los vehículos y registro por vehículo propio al guardar. Frenada, dirección, potencia y adherencia responden al desgaste. Quedan deformación completa, vuelcos y equilibrado con mando.
- **Actividades y consecuencias**. Retos adicionales de melodía y revelado en ocho locales. Cinco decisiones abren diez posibles cartas en español y catalán. La ayuda vecinal y los descuentos se activan al recoger sobres. Las decisiones antiguas sin registro individual mantienen los votos originales.
- **Pruebas**. Las 35 plantas se verifican con una consulta física sobre el suelo. Se prueban las diez rutas de correo con posiciones preparadas. La melodía se comprueba por secuencias de notas y su reproducción sonora queda pendiente de escucha en equipos físicos.

El último ajuste visual incorpora baldosas hidráulicas, barra de café, ficheros, copias fotográficas colgadas y mejoras en la ropa y el sombreado facial. Se repitieron las 385 pruebas después de este ajuste.

La [partida automatizada](qa/journey-ecos.txt) de 45 capítulos eligió publicar y llegó a «Puertas abiertas» en 4613,9 segundos simulados. Falta medir la duración con jugadores. Estos registros de campaña y estabilidad se tomaron antes del último ajuste visual. La [prueba de 43.200 pasos](qa/stress-ecos.txt) terminó con 1.811 nodos, los mismos que al inicio.

## Historial · Alpha 0.8 · Congost

La base recuperable es d14b91fbab25cf01978ec4cd517e64af87fa6ef8. El [registro](premium-godot/QA-CONGOST.txt) recoge 239 pruebas locales, incluyendo compra, aceleración y frenada de cada vehículo nuevo. Se midieron 23,43 km de campaña en el grafo y 98,42 km de encargos, con 177 tramos. La [primera partida automática](premium-godot/QA-JOURNEY-CONGOST.txt) con las nuevas pistas completó 45 capítulos en 4.278 segundos simulados. Falta medir con personas, validar todos los desenlaces jugando y ampliar la campaña hasta 8–12 horas.

- **Arte y rendimiento**. Se añaden arcos bicolores, caras redondeadas, transición de golpe y aterrizaje. Se agrupan piezas rígidas del tráfico, peatones y bancos. La calidad normal reduce resolución interna, sombras y distancia de detalle. Ver informe de la PR en Actions. Faltan modelado realista, interiores de vehículos y validación física.
- **Vehículos**. Hay 25 variantes paramétricas de cinco familias y cinco vehículos anteriores. Falta elaborar modelos específicos, daños por componentes y vuelcos. La potencia, masa, batalla y adherencia influyen en las variantes del concesionario.
- **Ciudad**. Hay cinco grupos con distintas tácticas, un refuerzo de interceptación en cruces a partir del nivel cuatro y cambios de rutina por horario. Quedan la reputación por facción, testigos y horarios con destinos propios.
- **Interiores**. Distribuciones, decoración y dos actividades con ocho premios por perfil. Falta independizar las plantas y ampliar las actividades.
- **Publicación**. Revisar la última ejecución de main, comprobar SHA256 y repetir el recorrido en dispositivos físicos. El objetivo GOLD sigue pendiente.

### Verificación de Congost

El [segundo recorrido](qa/journey-congost-final.txt) de la compilación 7e843a3 llegó a «Puertas abiertas» tras 4.231,1 segundos simulados. La [simulación de estabilidad](qa/stress-congost.txt) mantuvo 2.016 nodos al principio y al final de 43.200 pasos. La prueba de juego publicada utiliza un perfil nuevo y no acredita duración humana ni todos los desenlaces.

[GitHub Actions](https://github.com/ivan7800/La-Garriga-404/actions/runs/50651863056) ejecutó cinco minutos en Linux con llvmpipe y salida de 1280 × 720. Se comparan dos ejecuciones en máquinas virtuales con distinta configuración del perfil normal, que ahora usa escala 3D del 83 %, menor distancia de detalle y sombras más sencillas. No permite atribuir el cambio a una sola causa. Faltan medidas con GPU real. Los [resultados](qa/render-linux-congost.json) siguen por debajo de 30 FPS.

| Escena | FPS anteriores | FPS Congost | Pico anterior de llamadas de dibujo | Pico Congost |
|---|---:|---:|---:|---:|
| Passeig | 0,57 | 5,54 | 1303 | 495 |
| Tráfico | 0,90 | 8,10 | 1039 | 457 |
| Lluvia | 0,84 | 7,86 | 1048 | 471 |
| Persecución | 0,82 | 7,94 | 1154 | 488 |
| Noche | 0,82 | 7,94 | 1801 | 591 |

## Historial y objetivos de partida · El Passeig y las voces del Congost

El punto de recuperación es el commit 12a1a32f0ff4944f0bb96d1b3079a1225cbbc31e de la Alpha 0.7. La auditoría encontró Godot 4.8, una escena raíz con módulos GDScript, datos OSM y exportación por Actions. No se encontró AGENTS.md en main. El mapa mantiene la atribución ODbL. La edición clásica queda separada. REA se consultó como referencia. Las pruebas usan Godot directamente.

La base pasó 137 pruebas. Esta entrega pasa 157 localmente. La campaña automatizada registra 45 capítulos y un desenlace en 3042,5 s simulados a 20 Hz. Los 80 encargos se prueban mediante posiciones preparadas. El total de 165 tramos comprueba conectividad en el grafo. No garantiza ausencia de obstáculos. Las pruebas humanas y el objetivo de duración siguen pendientes.

[Guía y procedimientos](premium-godot/README.md) · [Pruebas](premium-godot/QA-ALPHA-0.8.txt) · [Recorrido](premium-godot/QA-JOURNEY-0.8.txt) · [Estado](DEVELOPMENT-STATE-404.json) · [CI y publicación](https://github.com/ivan7800/La-Garriga-404/actions)

## Trabajo posterior

1. **Arte**. Ampliar el esqueleto procedural del protagonista a los demás personajes, crear mallas deformables, integrar mezcla de animaciones, IK, acciones de escalada y natación. Completar flora mediterránea, relieve e iluminación.
2. **Conducción**. Ampliar el parque hasta 30 modelos distintos y sus interiores. Añadir transmisión, daños por componente, neumáticos, vuelcos, compraventa y fotografía.
3. **Ciudad**. Hay 24 coches y 46 peatones, dos bandas y cinco intensidades de búsqueda. Faltan testigos, despachos coordinados, horarios completos, transporte público y tres facciones.
4. **Historia**. Hay 45 capítulos cortos y 80 contratos por plantillas. Profundizar la variedad de objetivos, añadir consecuencias y acontecimientos y medir 8–12 h de campaña y 20–30 h totales con jugadores.
5. **Actividad y mundo**. Los 35 accesos comparten una sala con módulos. Crear interiores independientes, negocios, alquileres, 20 actividades diferenciadas y la ampliación geográfica. Quedan los objetivos completos de secretos, misterios y coleccionables.
6. **Interfaz y audio**. Completar aplicaciones del teléfono, accesibilidad, navegación y traducción, mezcla espacial, voces y programación musical más allá de los seis bucles.
7. **Rendimiento y distribución**. Medir GPU y CPU reales en Windows, Linux, móviles y Steam Deck. Probar mandos y sesiones largas. Validar instalador y AppImage en hardware real. Preparar APK, paquete Deck y validación en Safari. No certificar GOLD hasta acreditar las pruebas de juego, hardware, licencias y recuperación.

## Prueba gráfica en Linux y distribución

[PR 11](https://github.com/ivan7800/La-Garriga-404/pull/11) integrada en e2c9ebf0ed9e2f157794ef32bc75236793b754bc. Se superaron las pruebas del navegador, 43 pruebas de la edición clásica y 157 comprobaciones de Godot en los ejecutables de Windows y Linux. La prueba de 43.200 pasos sin pantalla pasó de 2.550 a 2.554 nodos.

[Informe de cinco minutos](qa/render-linux-software-08.json) de [Actions](https://github.com/ivan7800/La-Garriga-404/actions/runs/50647857290). El renderizador de CPU llvmpipe a 1280 × 720 dio medias de 0,57 a 0,90 FPS por escenario. La prueba valida que se generan frames e informes. El rendimiento medido es insuficiente para jugar. Los ceros de memoria son datos no disponibles en esta exportación. Hace falta perfilar las llamadas de dibujo, con un máximo de 1.801 de noche, y medir con GPU física.

Los paquetes adicionales se generan en packaging/desktop.sh. La integración comprueba las huellas de los componentes del AppImage, ejecuta las pruebas con extracción temporal y compara el ejecutable y los datos instalados por NSIS con el ZIP de Windows. Consultar el último flujo de main para el resultado de distribución. Las partidas se guardan fuera del directorio de instalación.

## Alpha 0.11 · Consolidación
Cierre técnico de Vespre y Carrers. El guardado del encargo 41 se comprueba al recrear la escena en un perfil temporal. Desde la raíz, tras importar con Godot 4.8, ejecutar en Linux:

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path premium-godot --script "$PWD/qa/reload-011.gd"
```

Comparar PRE y POST en qa/reload-011.txt. Las pruebas de transición usan posiciones preparadas. Para pasar a Beta quedan recorridos reales de los 80 encargos, revisión de colisiones, control con mando, mezcla de audio, tiempos de cuadro en GPU física, recuperación de perfiles anteriores, accesibilidad y evaluación humana. No publicar como GOLD hasta validar la misma compilación en cada plataforma objetivo.

## Alpha 0.12 · Estabilidad

**Estado de aceptación.** Continúa en Alpha. [Matriz de hardware y distribución](QA-FISICA-012.md). Los datos siguientes se obtuvieron con Godot 4.8 en Linux. El trabajo se hizo sobre los fuentes GDScript y los datos del mapa. REA no estaba instalado. La base de comparación es la Alpha 0.11, commit `e3b9264585a8671f8a3aff296f789f34dc37a1ee`.

### Recorridos a 20 pasos por segundo

- [Historia](qa/journey-012.txt). 45 capítulos en 3793,2 s simulados, final Puertas abiertas. La prueba empieza en Historia y omite el prólogo. Cambiaron la conducción, el piloto, las patrullas y las decisiones alcanzadas. La diferencia de tiempo no estima la duración humana ni el rendimiento gráfico.
- [Auditoría de 192 maniobras](qa/obstacles-vespre.csv). 101 tenían registrado un cuerpo estático, dos un cuerpo animado y 89 carecían de registro de contacto. Los tramos 36.1 y 4.1 reunían 121 y 26 avisos. En el [nuevo registro](qa/obstacles-012.csv) quedan 19, de los que dos corresponden al 36.1 y siete al 4.1. En conjunto hay 12 contactos estáticos, dos animados, uno con un personaje y cuatro sin contacto lateral en el instante de muestreo. El umbral es 1,8 s sin separarse más de un metro del punto de referencia. Puede activarse por maniobras lentas. Recalcular con `python qa/obstacles-012.py`.
- [80 encargos](qa/contracts-012.csv). 48 partidas individuales y ocho grupos de cuatro desde la posición inicial. Solo se selecciona el contador inicial de encargos. El piloto pide coches al contacto mediante la mecánica del juego, genera entradas de movimiento y llama a las acciones de interacción, combate y curación. No escribe posiciones ni fases. El total de 18 522,8 s incluye trayectos desde el origen repetidos. Las 172 recuperaciones de los encargos son independientes de las de Historia. Revisar 68 (24), 66 (21) y 50 (12). Ejecutar `bash qa/contracts-012.sh` después de importar el juego en Linux. La prueba se detiene si falla algún grupo.
- **Incidencias abiertas.** En la primera serie de ocho por grupo, el lote 25–32 se cerró en el 29 con señal 11 y un error de hilo de Godot. No se ha aislado la causa. El lote 57–64 agotó reintentos del 61 y hubo capturas consecutivas en el 69. La prueba individual de este último falló inicialmente. La telemetría mostró pérdida de velocidad al girar desde una calle sin salida. El piloto ahora vuelve a acelerar antes tras una captura. Se repitieron 29 y 69 con éxito. Comprobar partidas continuas, tiempos, daños y economía acumulados antes de pasar a Beta.
- Los recorridos y [la prueba de estabilidad](qa/endurance-012.txt) se midieron durante el desarrollo de esta Alpha, antes del ajuste visual de los brazos. Estabilidad pasó de 2358 a 2362 nodos en 43 200 pasos dentro del margen de diez. El registro no certifica ausencia de fugas.

### Verificaciones independientes

- [459 comprobaciones](premium-godot/QA-ALPHA-0.12.txt) y 43 pruebas de la edición clásica. Los controles de mando se comprueban con eventos sintéticos y los niveles por canal en decibelios. Quedan pendientes el tacto del mando, la escucha y las pruebas con jugadores.
- [Migración de una partida](qa/migration-012.txt). Ejecutar `bash qa/migrate-012.sh /ruta/al/repositorio-0.11` después de importar ambos proyectos con Godot. Esta prueba usa una posición preparada para guardar la parada intermedia del encargo 41 en 0.11. Dos procesos de 0.12 comprueban su recuperación y la persistencia de controles, contraste y volumen.
- Las pruebas de navegación no establecen FPS. Comparar CPU y GPU por separado, con resolución, controlador, escala y calidad documentados. No comercializar mientras falte aceptación de la misma compilación.

**Mando virtual.** Se reprodujo un fallo de activación del botón Jugar con A. Tras vincular las acciones de interfaz y aislar la cruceta de los atajos de juego durante la pausa, se completaron [18 verificaciones](qa/virtual-pad-012.txt). Desde la raíz en Linux, ejecutar `XDG_DATA_HOME="$(mktemp -d)" godot --headless --path premium-godot --fixed-fps 60 --script "$PWD/qa/virtual-pad-012.gd"`. Incluye foco, inicio, cámara, teléfono, stick, pausa, silencio y presencia de audio. No cubre el controlador físico ni la salida acústica.

**Pruebas consecutivas adicionales.** Al repetir 65–72, el piloto agotó el límite de tiempo del tramo del 66. Los ensayos individuales no garantizan la progresión con un coche que conserva daños o con otra orientación de llegada. Hay que reproducir el atasco en la partida continua y separar los fallos de navegación de los del juego.

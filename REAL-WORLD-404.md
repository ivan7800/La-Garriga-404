# REAL WORLD 404 · fase GEO 0.99.2 RC

## Datos verificados

- © ICGC, CC BY 4.0: MDT LiDAR 2021–2023, 5 m de origen. Recorte ETRS89 / UTM 31N (EPSG:25831), límites 438300, 4613100, 442450, 4616650; 830 × 710 muestras, cobertura válida 100 %, cotas 209,663–671,151 m. Compilador reproducible: `tools/import-real-terrain.py`.
- Malla en coordenadas canónicas existentes (desplazamiento respecto al origen OSM: +95,23 m X y +189 m Z): 131 × 108 muestras generales (~28,54 m); zona detallada 89 × 107 (~14,27 m). Costuras interpoladas y triangulación compartida por física y render. Cota de referencia: 251,1 m. Datos derivados `premium-godot/data/terrain-real.json`, SHA256 7f2d747c7f7915f9b946c620f52152849cfe2ba20001c4cfc320b75c45998cc1.
- Ortofoto territorial color 2025, capa `ortofoto_25cm_color_2025`, WMS 1.1.1, EPSG:4326, bbox 2.2608418773,41.6696000270,2.3054892900,41.6970633122; JPEG 2048 × 1686 (~1,8 m/píxel en el juego, no 25 cm), SHA256 040128ff17cebaca6e951c7c53c81464c347ddfc5784176fbaf9fe1bf730dc93. Georreferenciación X/Z y textura de detalle, sólo sobre suelo. Fuentes: [ATTRIBUTION.md](ATTRIBUTION.md).

## Evidencia local

- Autopruebas generales: 520/520.
- Recorrido físico en DEM: a pie y vehículo, diez comprobaciones de actores; QA sectorial, continuidad y paridad física.
- Material y carga de ortofoto en ambos modos; regresión de transmisión y economía diaria.
- 224 sectores, 77.257 triángulos activos de geometría del mundo en modo relieve; no es una medición de FPS.

## Límites y siguientes fases

Se preservan huellas OSM, calles, IDs, misiones, perfiles y formato de guardado; la vista plana sigue disponible. El relieve anterior queda como alternativa. La ortofoto es una vista cenital, no una textura de fachadas; en primer plano se mezcla con materiales existentes. Las fachadas e interiores reales no se han reconstruido. El ajuste de alturas se documenta más abajo.

Siguientes prioridades: patrimonio y siluetas; aceras, pasos y mobiliario; iluminación, vegetación y señalización; revisión visual de rutas representativas y rendimiento en hardware real. No se declara GOLD sin aceptación de la matriz física y humana.


## Real World Urban · 0.99.3 RC

- MDT y MDTe ICGC, 1 m, LiDAR 2021–2023. Recorte ETRS89 / UTM 31N: 439650, 4613900, 441250, 4615880. Altura estimada mediante mediana de la diferencia MDTe−MDT dentro de la huella OSM: mínimo 6 muestras, 60 % de cobertura de píxeles positivos, rango intercuartílico ≤ 5 m. No equivale a levantamiento de fachadas o altura estructural exacta.
- 1.117 mediciones aceptadas de 1.376 edificios (81,2 %), rango 3,0–21,7 m. Excluidos 128 de autoría/altura declarada, 33 de altura mixta, 72 de bajo soporte y 26 extremos. No se modifican las huellas ni los edificios nominados. La geometría conserva los ajustes de separación de vías existentes.
- Datos derivados: `premium-godot/data/building-heights.json` SHA256 8263fb35add52911b57ae7aac07bd00813f217e0181ac95d28f388dc77125248. Compilador `tools/import-building-heights.py`; hashes de las fuentes y del mapa en el JSON.
- Validación: 95 sectores de fachadas regenerados; firma de datos para impedir reutilizar caché de alturas anterior; QA de material, terreno, conducción, ciudad y guardado. CI y pruebas físicas pendientes.


## Real World Streets · 0.99.4 RC

- 422 cubiertas inclinadas originales en edificios genéricos con huellas rectangulares compatibles. Se usa una única función de triangulación en ambos modos. Conserva la huella y alero; el faldón y cumbrera (0,65–2,1 m sobre el alero) son una interpretación, no una medición de altura de cubierta. Los inmuebles con nombre o fachada cívica, industrial, singular o huellas irregulares conservan su representación anterior. No se altera el mapa de navegación.
- 2.822 tramos visuales de pasos OSM y aceras interpretadas (no son 2.822 calles ni un inventario topográfico). La anchura se estima; materiales originales compartidos y suelo físico DEM intacto.
- Fachadas de proximidad: contraventanas y alféizares, actualización de detalle por cambio de zona, noche o preset. Teja original reutilizada en ambos modos, sin texturas ajenas.
- Pruebas: misma selección de cubiertas en ambos renderizadores; área de proyección y orientación del polígono, edificios nominados intactos, etiquetas de material, preservación de paredes y paridad de colisión, recorridos y perfiles. Render y benchmark GitHub pendientes; la GPU física sigue sin certificar.

Fuentes de los cambios previos integrados: [PR 48](https://github.com/ivan7800/La-Garriga-404/pull/48) y [PR 49](https://github.com/ivan7800/La-Garriga-404/pull/49), CI exitoso antes de fusionar. Despliegue de 0.99.3 aún en proceso al preparar esta fase.


## Real World Heritage · 0.99.5 RC

- 14 conjuntos existentes, 40 elementos visuales proyectados a la altura de la geometría DEM, reutilizando directamente los recursos Mesh y Material. Incluye la Illa Raspall (Casa Barbey, Torre Iris, La Bombonera y Casa Barraquer), cubiertas de lugares emblemáticos y accesos cívicos existentes. No se crean copias de estado, scripts o cuerpos físicos.
- Ocho manecillas del reloj de Sant Esteve sincronizadas con la fuente original del juego. En cubiertas, el anclaje se calcula con el mismo alero que la malla DEM; portales usan el terreno local. No se adapta todavía la marquesina longitudinal de la estación, que requiere muestreo a lo largo de toda su estructura.
- Tonalidad de fachadas menos lavada; dos nuevas capturas CI específicas de Casa Barbey y Torre Iris sobre el relieve. Capturas por software y aceptación humana/visual física pendientes. Modelos originales estilizados, no levantamiento de fachadas exactas.


## Real World Terrain Surfaces · 0.99.6 RC

Las capas de carretera, pavimento, caminos, cauce y ferrocarril se recortan contra cada triángulo de terreno (incluido el borde entre resolutions) y se elevan por una separación constante. Elimina las intersecciones geométricas por interpolación aproximada sin cambiar terreno físico, rutas o partidas. Anchuras y pavimentos siguen siendo interpretaciones donde no se midieron.

QA geométrica local: 69.510 vértices de carretera (23.170 triángulos); error máximo en centroides respecto al plano de terreno de **0,0000577 m**, error relativo máximo de área proyectada 0,000018, y 66.611 triángulos de colisión inalterados. La geometría visual total pasa de 94.177 a 121.675 triángulos agrupados en 224 sectores. CI debe demostrar rendimiento y captura gráfica; no es una medición de precisión topográfica del LiDAR.


## Real World Passeig · 0.99.7 RC

- 32 conjuntos originales de farolas, 67 nodos visuales (tres placas radio incluidas); no son nuevos objetos físicos ni ubicaciones topográficas medidas. Las bombillas comparten material y energía con el motor climático existente. Cada base se eleva con el mismo DEM físico.
- 32 halos originales en una sola instancia MultiMesh, sin luz adicional por halo. En vista jugable se seleccionan como máximo cuatro fuentes próximas (dos en calidad baja), atenuación, color y energía de la fuente original; sin sombras dinámicas añadidas. Día, distancia e interiores desactivan las luces según corresponda.
- QA comprueba alineación, identidad de recursos, placas, material y límites de luces. La prueba gráfica CI añade capturas diurna/nocturna del mismo punto de El Passeig e inspección de las transformaciones del lote en render real. QA local: material, paridad sectorial, recorrido DEM, transmisión, seguridad de publicación, guardado 25/25, autopruebas 520/520 y web 48/48 superadas. Pendientes CI y prueba humana de GPU.
- Fases 0.99.5 y 0.99.6 fusionadas tras CI completo: [#51](https://github.com/ivan7800/La-Garriga-404/pull/51), [#52](https://github.com/ivan7800/La-Garriga-404/pull/52). Próximos objetivos: mobiliario adicional, estación longitudinal, detalle de fachadas y revisión de recorridos.


## Real World Transport · 0.99.8 RC

- Funciones compartidas de trazado entre el mundo plano y el DEM: 3.110 marcas discontinuas de carretera, 52 tramos de raíles (dos por segmento existente), mismos ejes y patrón original. Desnivel de pintura frente al plano DEM comprobado por centroides; error máximo 0,0000466 m. Son marcas interpretadas, no registro real de la normativa o estado de cada calle.
- La estación reutiliza la malla original de marquesina, andén y bancos, con 5.734 vértices, colores, índices y materiales preservados; proyección por vértice y corrección de normales por la pendiente local. Rótulo original «LA GARRIGA» ajustado individualmente. No es nivelación topográfica del andén ni se añaden superficies físicas o cambios de vías. No se garantiza una reconstrucción exacta de la estación.
- Geometría DEM visual 131.287 triángulos (224 sectores), física 66.611 sin cambios. QA local: material, sectorización, recorrido DEM, transmisión, seguridad, guardados 25/25, autopruebas 520/520 y web 48/48 superadas. CI debe comprobar la relación coste/calidad y la nueva captura de estación. La aprobación depende de la fase [#53](https://github.com/ivan7800/La-Garriga-404/pull/53) y de sus propios controles.

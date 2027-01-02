# Puertas de aceptación · Omega 404

## Plan maestro aprobado · Alpha 0.91.0

La 0.90.0 está publicada en `f8bfba5` y la ejecución [113](https://github.com/ivan7800/La-Garriga-404/actions/runs/53147144506) confirmó Pages. La optimización 0.91.0 añade paridad geométrica, comparación en renderizador de software y pruebas de transición del relieve. Conservamos objetivos físicos (720p, 30 FPS, 24 FPS en el 1 % bajo y p95 hasta 41,7 ms) y aceptación humana. Los resultados históricos inferiores se conservan como evidencia de su propia revisión.


**Alpha 0.14 · Gameplay Revolution.** Base publicada `90f29ad`. Rama de desarrollo `alpha-014-gameplay`, código jugable `395306d`. Se ha autorizado publicar esta Alpha en main. La aprobación comercial sigue pendiente.

| Puerta | Revisión 0.14 en Linux con Godot 4.8 |
|---|---|
| G0 | VERIFICADO. Se comprobó el SHA de origen y el éxito de la ejecución 51940957684 de la base |
| G1 | PENDIENTE. [Diagnóstico de avisos y regresiones](qa/014/README.md). El encargo 72 preparado bajó de 18 a 4 avisos tras corregir al piloto; falta repetir 1–80 y revisar cruces en ambas direcciones con entrada manual y otros estados de tráfico |
| G2 | BLOQUEADO para aceptación física. [Medición de población](qa/014/measure.log) sin pantalla. Mantener el presupuesto de 720p, 30 FPS, 24 FPS en el 1 % bajo y p95 hasta 41,7 ms |
| G3 | PENDIENTE. [Carrera](qa/014/web-race.png) y [huida](qa/014/web-chase.png) en Chromium. Revisar movimiento y cámara con una persona |
| G4 | PENDIENTE. [Pruebas del motor](qa/014/omega.log) con suspensión, efectos, controles y combate. Faltan mando, escucha y valoración humana |
| G5 | PENDIENTE. [Tres pasadas](qa/014/slice.log) de 690,4 segundos simulados. Falta aceptación conjunta |
| G6–G11 | Se conservan las dependencias de la matriz anterior. Sin ampliación de mapa ni modos y sin declaración RC o GOLD |

## Historial de la Alpha anterior

Entorno local para las filas siguientes, salvo indicación distinta, Linux compartido con cuatro CPU virtuales, 32 GiB de límite y Godot 4.8 estable 6b1d9928d. Las pruebas sin pantalla usan perfiles temporales. Las mediciones gráficas locales usan Mesa por software. El [estado de continuidad](DEVELOPMENT-STATE-404.json) y el [registro de cambios](CHANGELOG.md) vinculan revisiones y evidencias.

| Puerta | Estado y revisión | Evidencia y decisión |
|---|---|---|
| G0 · Auditoría | VERIFICADO · 663dafa, 00c7934 | Main y [Actions 50869562357](https://github.com/ivan7800/La-Garriga-404/actions/runs/50869562357) de la base comprobados. 479/479, 43/43 y 95 sectores. [Inventario](AUDITORIA-404.md) y [alcance](SCOPE_LOCK.md). Sin CI del candidato local |
| G1 · Estabilidad | PENDIENTE · 3d3aa21, a1d081d, 5c829e3, 03a2e38 | [Guardado](qa/save-after.log) 25/25, [80 encargos](qa/routes/README.md) desde cero incluidos 14, 16, 17, 33 y 56. [Impactos](qa/omega/collisions.log) corregidos. Falta revisar cruces y descartar bloqueos con entradas y tráfico variables |
| G2 · Rendimiento | BLOQUEADO · 7bf9ad9, ce49ec7 | [Perfilado](PERFORMANCE-404.md) y [presupuestos](PERFORMANCE_BUDGET.json). Recarga optimizada. Prueba de fluidez FALLIDA en llvmpipe y Vulkan no disponible. Falta Intel UHD física y medición GPU separada |
| G3 · Dirección | IMPLEMENTADO · 00c7934, ce081a3 | [Referencias](REFERENCES.md), [reglas](ART_BIBLE.md) y [comparación de cuatro ambientes](VERTICAL_SLICE.md). Verificar fachadas, cabina, densidad y legibilidad en movimiento |
| G4 · Sensaciones | PENDIENTE · d34190a, ce081a3, 187f9c0 | [29 pruebas](qa/omega/drive.log), [contactos reales del motor](qa/omega/collisions.log) y [transiciones](qa/omega/check.log). Probar mando, tacto, audio, cámara y comodidad según [GAME_FEEL](GAME_FEEL.md) |
| G5 · Tramo piloto | PENDIENTE · 5c829e3, 187f9c0 | [Tres pasadas](VERTICAL_SLICE.md) y dos modos aislados con victorias y derrotas. Sin aprobación técnica, artística y humana conjunta. Aplicar [protocolo físico](HUMAN_PLAYTEST.md) |
| G6 · Expansión | BLOQUEADO · alcance de 00c7934 | Requiere G5. Sin extensión de estilos a más sectores, nuevos barrios, contenido o modos adicionales |
| G7 · Campaña | PENDIENTE · 5c829e3 | [Registro de QA](QA-404.md) con 45 capítulos por ruta, cinco finales y 80 encargos seguidos. Economía, policía e interiores con pruebas parciales. El incidente de emergencias existente ya permite ayuda opcional durante exploración libre, con pago único y sirena atenuada; falta valorarlo con personas. Completar revisión humana y balance tras G5 |
| G8 · Pulido | PENDIENTE · 187f9c0 | Español y catalán, opciones gráficas, confort y entrada táctil. [Prueba del teléfono](qa/omega/web.log). Falta revisión integral de traducción, mezcla, accesibilidad y rendimiento en dispositivos |
| G9 · QA final | BLOQUEADO · 187f9c0 | [ZIP](qa/omega/archives.log) de un mismo SHA, [instalación Linux](qa/omega/installed.log) y [estrés acelerado](qa/omega/candidate-stress.log). Falta repetir con reloj real sobre el último SHA, CI, Windows nativo, instaladores, licencias y matriz física |
| G10 · RC | BLOQUEADO · 187f9c0 | G1–G9 siguen abiertos. Sin declaración de cero P0/P1 ni de compatibilidad completa |
| G11 · GOLD | BLOQUEADO · 187f9c0 | Exige G10 y todos los criterios del apartado 23. Faltan aceptación humana y de hardware, calidad comercial y autorización posterior independiente para publicar |

## Criterios de GOLD

Se ha fijado el alcance de trabajo. Hay evidencia de recorridos consecutivos, cinco desenlaces, recuperación de partidas y pruebas automatizadas. La aceptación de campaña completa por jugadores sigue abierta. Los avisos de falta de avance y posibles regresiones requieren revisión antes de certificar cero defectos críticos. Siguen abiertos rendimiento físico, controles, escucha, interfaz completa, sustitución de recursos provisionales críticos, licencias, instaladores, compatibilidad por plataforma, validación humana y documentación comercial.

La rama conserva la campaña y sus modos anteriores. La física arcade, la competición y sus récords están en el piloto. La suspensión es visual y la simulación es plana. Faltan pruebas exhaustivas de bordillos, penetración y choques simultáneos, cristales, piezas, chispas, sonido por superficie y comportamiento del tráfico en situaciones más complejas. El firme mojado del piloto cambia el agarre. La meteorología visual completa pertenece a la campaña. Se aplazan los modos opcionales, la repetición y la cámara lenta conforme a las dependencias de G5. REA no estaba disponible. Se usaron fuentes y pruebas del proyecto.

## Radio Foundation · 0.91.1

Candidato anticipado a la fase RADIO-ENGINE-404. Aceptación técnica: 12 emisoras, dos locuciones, recuperación de estación/volumen de un perfil, biblioteca OGG local, silencio/fundido, audio contextual y UI táctil web en la regresión. Las metas de catálogo completo y escucha humana permanecen abiertas. No es GOLD.

## Physical Terrain · 0.92.0

Primera entrega de soporte DEM físico para el personaje y vehículo activo en la vista de relieve. Se conservan las 50.931 caras de colisión de suelo y edificios; las cuatro muestras de rayos en CI local usaron entre 800 y 10.880 caras activas por posición. La prueba en una calle inclinada recorrió 15,76 m a pie (+1,66 m) y 9,22 m en vehículo (+0,92 m), verificó salto, aterrizaje y bloqueo por pared. Falta sustituir el resto de la simulación plana (tráfico, interiores y actores), suspensión completa, evaluación humana y GPU física. No se declara GOLD.

## Mediterranean Visuals · 0.93.0

La primera revisión visual del relieve incorpora siete categorías de material, atlas original y vegetación instanciada sobre zonas verdes OSM. El QA local verificó 95 plantas en 40 lotes, sin invadir edificios o carreteras; se conserva el presupuesto y paridad geométrica. CI captura tres ambientes con renderizador de software, además de la comparación de rendimiento. La evaluación humana de estética, legibilidad y hardware físico sigue abierta.

## Driving Dynamics · 0.94.0

Pruebas deterministas de marchas 1–5, cambio descendente, reversa, embrague, calado, bicicleta, RPM y orientación del coche sobre la malla DEM. Se mantiene la aceleración arcade de las misiones; la interrupción de par es exclusiva del modo Conducción. No se proclama suspensión física completa ni aceptación del volante/mando real.


## Living Streets · 0.95.0

Identidad estable para los 46 vecinos, 46/46 rutas en el escenario determinista, máximo una solicitud A* por actualización, estancia interior sin colisión en calle, salida al cambiar el destino y vuelta a la circulación clásica al cambiar de modo. La aceptación del comportamiento en jornadas completas y el rendimiento en hardware físico sigue abierta.


## Neighbourhood Economy · 0.96.0

Doce comprobaciones de liquidación diaria, saldo/recibos/préstamo, abonos parciales, amortización, interfaz bilingüe, fallo de escritura en descanso y amortización, reintento y restauración en formato de perfil existente. Sigue pendiente el equilibrio económico durante sesiones humanas completas.


## Living Calendar · 0.97.0

Cuatro eventos ficticios recurrentes, trece comprobaciones de horario, rutas de vecinos, asistencia única, costes, migración, guardado, menú bilingüe y texto de radio local. Siguen pendientes variedad de acontecimientos, participación física humana y locución dinámica.


## Radio Expansion · 0.97.1

Catálogo de 22 composiciones originales y dos locuciones bilingües; 31 min 6 s de contenido único. Se comprueba cada tema, el ciclo completo sin repetición, reescaneo, fundido, volumen y biblioteca personal. Escucha humana, catálogo completo de 220 composiciones y programación hablada dinámica siguen pendientes.


## Mystery Archive · 0.98.0

Dieciocho comprobaciones de pistas, límites, desenlaces bloqueados, guardado fallido, persistencia al reiniciar, migración y ambos idiomas. Consultar [matriz física de GOLD](GOLD-VALIDATION-404.md). Sin certificación de campaña larga.


## Release safety · 0.99.0 RC

33 comprobaciones locales: bloqueo de cambio de perfil tras guardado fallido, pausa conservada, recuperación de opciones y radio, reintento correcto y límites de botones de once pantallas en español y catalán. La candidata técnica no equivale a GOLD; la matriz de hardware y aceptación humana continúa abierta.

## Urban terrain collision · 0.99.1 RC

Diez comprobaciones nuevas: formas originales de tráfico y peatones en el DEM, prueba de rayo, bloqueo del personaje, retirada de cuerpos ocultos y lejanos, desactivación de máscaras y exclusión del vehículo activo. Se mantienen los recorridos DEM de la RC previa y el formato de guardado. Falta evidencia física y humana; no se declara GOLD.

## Real World GEO · 0.99.2 RC

Verificar fuente y cobertura, continuidad de la transición de malla, correspondencia entre triángulos físicos y visuales, recorrido a pie y en coche, material en modo plano y relieve, regresión del motor y almacenamiento. No se certifica fidelidad arquitectónica ni rendimiento físico. Documentación: [REAL-WORLD-404.md](REAL-WORLD-404.md).

## Real World Urban · 0.99.3 RC

Comprobar el número de alturas aceptadas, conservación de todas las huellas con el ajuste vial anterior, IDs, edificios nominados, coherencia de alturas entre modos, firma de caché, regeneración de los 95 sectores y regresión de movimiento y perfiles. No certifica fidelidad de fachadas ni rendimiento en hardware.

## Real World Streets · 0.99.4 RC

Verificar cubiertas compartidas, huella proyectada exacta y ambas orientaciones; conservar edificios nominados, colisión de paredes y terrario DEM, caminos y navegación canónica. Material de teja compartido, aceras cosméticas y decorado de proximidad, regresión de movimiento y perfiles. Verificar capturas de día, lluvia y noche y benchmark de software; no certifica fotogrametría ni GPU real.

## Real World Heritage · 0.99.5 RC

Comprobar todas las piezas registradas, uso de las mismas mallas/materiales sin scripts o cuerpos físicos duplicados, anclaje del alero DEM, reloj sincronizado y preservación de la simulación. Capturas específicas de Casa Barbey y Torre Iris en CI; no afirmar fidelidad fotogramétrica ni certificación física.

## Real World Terrain Surfaces · 0.99.6 RC

Verificar cada triángulo de carretera contra plano físico en centroides, conservación de área de la banda proyectada, continuidad de costuras y paridad exacta física. Mantener navegación y perfiles. Render y benchmark requeridos debido al aumento de geometría visual.

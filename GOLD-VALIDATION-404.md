# LIVING WORLD GOLD EDITION · Validación de entrega

**Estado: candidata técnica 0.99.8; GOLD pendiente.** La fusión de una fase y un CI verde no equivalen a certificar GOLD.
Esta matriz conserva las exigencias de `ACCEPTANCE_GATES.md`. Se debe repetir sobre
el SHA exacto de la futura RC, sin sustituir pruebas físicas por eventos sintéticos.

## Evidencia automatizada ya disponible (2 de enero de 2027)

| Fase | PR | Evidencia |
|---|---|---|
| 0.91.0 | #35 | QA, Windows, comparación de render de software y despliegue Pages |
| 0.91.1 | #36 | Radio original, 12 estaciones, recuperación y web/PWA |
| 0.92.0 | #37 | Colisión DEM por sectores y recorrido a pie/en vehículo; Pages |
| 0.93.0 | #38 | CI verde, capturas diurna, lluvia y noche por software |
| 0.94.0 | #39 | CI verde, transmisión y pose visual de cuatro puntos |
| 0.95.0 | #40 | CI verde, 46/46 rutas de vecinos en el escenario de referencia |
| 0.96.0 | #41 | CI verde y Pages confirmado, transacciones y fallo de escritura reproducido |
| 0.97.0 | #42 | CI verde, eventos y agenda |
| 0.97.1 | #43 | CI verde, catálogo radio ampliado |
| 0.98.0 | #44 | CI verde y Pages confirmado, archivo de desenlaces |
| 0.99.0 | #45 | CI verde, Pages confirmado, 6 recorridos completos de 45 capítulos y cinco desenlaces, 80/80 encargos, 43.200 pasos de resistencia acelerada |
| 0.99.1 | publicado | CI verde y Pages confirmado; 10 comprobaciones de colisiones urbanas sobre DEM |
| 0.99.2 | #48 | CI test, Windows y benchmark superados; LiDAR y ortofoto oficiales, fusionado en main |
| 0.99.3 | #49 | CI test, Windows y benchmark superados; 1.117 alturas estimadas, fusionado en main |
| 0.99.4 | #50 | 422 cubiertas, 2.822 tramos peatonales/acerado interpretado; CI y Pages superados |
| 0.99.5 | #51 | 14 conjuntos patrimoniales y 8 manecillas proyectadas; CI [53221364618](https://github.com/ivan7800/La-Garriga-404/actions/runs/53221364618) superado, fusionado |
| 0.99.6 | #52 | Capas viales ajustadas a triángulos reales; CI [53222053572](https://github.com/ivan7800/La-Garriga-404/actions/runs/53222053572) superado, fusionado |
| 0.99.7 | #53 | 32 farolas y tres placas originales proyectadas; luces acotadas, CI en curso |
| 0.99.8 | candidato | Marcas viales, raíles y estación proyectados; CI pendiente |

Los benchmarks usan un renderizador de software y **no** acreditan FPS en GPU real.
Los recorridos y las interacciones programadas no acreditan calidad de experiencia,
duración humana, control físico ni ausencia de todos los defectos.

## Matriz física obligatoria antes de GOLD

| Plataforma | Configuración mínima de prueba | Criterio propuesto de aceptación | Estado |
|---|---|---|---|
| Windows 11 | iGPU de portátil, 8 GB RAM; teclado/ratón | Perfil bajo, 720p, 30 FPS objetivo; 30 min sin bloqueo; reinstalación preserva perfil | Pendiente |
| Windows 11 | GPU discreta, 1080p, mando XInput | Perfil normal 60 FPS objetivo; conducción, interiores, lluvia/noche, 60 min | Pendiente |
| Linux | Mint/Ubuntu, iGPU, ZIP/AppImage | Arranque, gráficos/audio, mando y guardado, 30 FPS objetivo a 720p | Pendiente |
| Steam Deck | SteamOS, pantalla 1280×800 | Mando, foco, teclado virtual, suspensión/reanudación, 30 FPS objetivo | Pendiente |
| Android | Chrome/WebGL2, pantalla táctil | Carga PWA, instalación si disponible, 30 min; sin controles solapados; perf/temperatura | Pendiente |
| iOS/iPadOS | Safari, pantalla táctil | WebGL, audio tras gesto, orientación, cierre/reapertura y guardado | Pendiente |
| Volante y pedales | Dispositivo físico reconocido por sistema | Calibración, marcha, frenado, desconexión y fallback | Pendiente |

Los FPS son objetivos, no datos medidos ni garantías. Registrar mediana y 1 % bajo,
resolución interna, perfil, GPU/controlador, temperatura si disponible y duración.
Si no se alcanza la meta, ajustar perfil y repetir. No declarar plataforma soportada
como certificada hasta pasar pruebas en ella.

## Guion de aceptación humana (mismo SHA)

1. Nueva partida, menú, modos, teclado/mando/táctil, idioma español y catalán.
2. Vida libre: trabajar, comprar, comer, dormir, pagar recibos, evento, hablar con
   vecinos, guardar y cargar; comprobar que no se duplica dinero ni asistencia.
3. Conducción: arrancar, marchas, marcha atrás, pendiente, frenada, choque y reparación.
   Confirmar que no se producen atascos, penetraciones, bloqueos ni mareo excesivo.
4. Viajar y explorar el barrio y sus 39 accesos. Verificar señalización y GPS.
5. Completar la historia de 45 capítulos, todos los desenlaces de campaña y los
   80 encargos, midiendo duración y obstáculos. Completar también el caso 03:04 y
   sus tres desenlaces. No confundir ejecución acelerada con duración humana.
6. Radio: escuchar cada composición, boletín y cambio de pista en auriculares y
   altavoces. Verificar inteligibilidad, mezcla de motor, lluvia, interior/exterior,
   apagado, pausa, sintonía, biblioteca local y acción de usuario en web.
7. Guardar durante una transición, cerrar, cargar, migrar un perfil previo y verificar
   restauración con copia de seguridad. Prueba de almacenamiento no disponible.
8. Sesión continua de 60 minutos por plataforma; revisar crashes, errores de consola,
   recursos, memoria y desgaste de rendimiento. Verificar distribución y huellas SHA256.

## Evidencia que debe entregar cada prueba

SHA y versión; enlace a la build; sistema operativo, GPU, RAM, mando y perfil;
fecha, pasos, resultado esperado/obtenido, capturas o registro, FPS cuando proceda,
incidencias y severidad. No marcar aceptación sin los datos. Mantener P0/P1 abiertos
hasta reproducir y corregir, repetir regresión sobre el mismo SHA y obtener aceptación
humana final. La radio GOLD requiere ampliar el objetivo de catálogo y programación;
la suspensión completa, movimiento dinámico de actores sobre terreno físico (ya se proyectan colisiones de proximidad), fidelidad urbana y profundización
de contenidos todavía son objetivos abiertos, no funcionalidades certificadas.

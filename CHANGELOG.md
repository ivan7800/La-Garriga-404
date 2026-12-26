# Cambios de Omega 404 v3.2 · Alpha local

## Alpha 0.14 · Gameplay Revolution

La revisión 395306d introduce suspensión con transferencia de carga, frenada por eje, cámara reactiva, impactos, respuesta de combate, captura policial con visión directa y seguimiento progresivo del tráfico. [Pruebas y limitaciones](qa/014/README.md).

## Seguimiento publicado en main

La web instalable quedó en `9c464e5` y la puntuación arcade de rebotes cómicos en `82b99e5`. `ac4943c` convierte el incidente de emergencia existente en una interacción opcional: acercarse, ayudar, cobrar 125 CR una vez y oír la sirena atenuada por distancia. No añade mapa ni encargos. La campaña completa sigue pendiente de revisión humana y de las puertas G1–G5.

`d97e082` limita la frenada del tráfico a obstáculos que ocupan su carril y registra la identidad de los contactos del conductor automático. La repetición preparada del encargo 72 terminó; sus 18 avisos procedían del mismo coche detenido. El atasco del piloto sigue bajo investigación y G1 permanece abierta.

`2fe1672` corrige la maniobra del piloto cuando retrocede hacia un coche que lo sigue. En el encargo 72 preparado bajó de 18 a 4 avisos. Terminaron también los encargos 69–72 seguidos y el 50 preparado. Falta repetir 1–80 y revisar el manejo humano; G1 continúa abierta.

## Historial anterior


La versión jugable de esta entrega es `187f9c064ee3e22bdbda5b7a72713aa077763ed1`, sobre [main 663dafa](https://github.com/ivan7800/La-Garriga-404/commit/663dafa8973233174e93544823fc0c983826e7a0). Los enlaces públicos anteriores del juego corresponden a otra compilación. No se ha publicado esta rama.

| Cambio | Revisión | Comprobación y decisión |
|---|---|---|
| Congelar el alcance y fijar referencias | 00c7934 | Mantener Godot 4.8 y el clásico separado. Inventario en AUDITORIA-404.md |
| Evitar que una escritura fallida destruya un registro válido | 3d3aa21 | De 10/25 a 25/25 en guardado. Conservar lectura de JSON y CFG antiguos y la doble copia |
| Separar la física de competición de la progresión | d34190a | 29/29. Mantener el controlador propio en el piloto por el control de agarre, giro, daño y puntuación. La comparación con VehicleBody3D cubre aceleración y frenada |
| Resolver maniobras repetidas y falta de autonomía | a1d081d | Tramo 14–17 preparado con 5 avisos frente a 17. El 17 desde inicio limpio terminó dentro de plazo. Conservar tiempos y asistencia desde el contacto |
| Evitar reconstrucciones al volver a un sector | 7bf9ad9 | Conservar seis mallas ligeras por la reducción del p99 de recarga. Ver coste en PERFORMANCE-404.md |
| Integrar piloto, idiomas, perfiles y ajustes | ce081a3 | Carrera y huida en El Passeig, nitro, daños, rival, tráfico, controles y récords separados. Verificación de cambio de escena y retorno sin modificar el guardado |
| Validar decisiones del menú | 6b97e00 | Cinco selecciones por partida, cinco desenlaces diferentes |
| Incluir pruebas en la exportación y corregir el arranque en release | 76b1d22 y ce49ec7 | La plantilla no aceptaba una ruta de escena. Se conserva la entrada desde inicio y se añade el argumento --overdrive |
| Evitar atascos del conductor automático | 5c829e3 | A pie sondear el espacio de la cápsula. En coche retroceder y consultar un desvío sin cambiar el mapa de juego. Pruebas de cabina sincronizadas con la física |
| Evitar errores al impactar con cuerpos estáticos | 03a2e38 | 32 mensajes de error en cuatro impactos y contacto continuado, cero al filtrar por tipo. Prueba añadida a qa/omega.sh antes de exportar |
| Corregir símbolos ausentes en el navegador | 7c93f31 y 187f9c0 | Usar leyendas táctiles de la fuente incorporada y probar HUD y controles con dos dedos |

## Volver atrás

Conservar la carpeta de la versión anterior y una copia de los perfiles antes de cambiar de versión. Extraer cada paquete completo en una carpeta distinta. No mezclar ejecutables y datos. Para retirar un cambio de código, abrir una rama de corrección, ejecutar `git revert SHA` y repetir [QA](QA-404.md) junto con las pruebas dependientes. Si se retiran varios cambios, empezar por los más recientes. Evitar la revisión ce49ec7 para jugar con bolardos por el error descrito. No reescribir el historial.

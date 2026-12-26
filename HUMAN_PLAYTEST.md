# Prueba física de Omega 404

**Estado pendiente.** Nadie ha aportado aún una sesión humana de esta compilación. Registrar por separado cada equipo y cada jugador mediante un identificador anónimo.

## Preparación

1. Usar los ZIP de `395306d` con [estas sumas para las compilaciones locales](qa/014/SHA256.txt). Extraer todo en una carpeta nueva. Respaldar LaGarrigaVice404-Premium y elegir un perfil de prueba libre. En Windows abrir JUGAR-LIGERO.cmd y en Linux ejecutar `sh jugar-ligero.sh`. Seleccionar 1280 × 720 y activar FPS. Anotar versión del sistema, CPU, GPU exacta, controlador, RAM, alimentación, pantalla, escala y calidad.
2. En Intel UHD ejecutar Medir-GPU.cmd o `sh medir-gpu.sh` cuatro veces sin cambiar el tamaño de la ventana ni otras opciones. Mantener el juego en primer plano. Cada ejecución mide cinco tramos de un minuto. Conservar los JSON y CSV de la carpeta de datos. El primer recorrido calienta las cachés. Desde el repositorio, con Python 3, contrastar las medianas de los otros tres mediante `python3 qa/omega/physical.py calentamiento.json vuelta1.json vuelta2.json vuelta3.json`, usando los nombres reales de los informes.
3. Revisar la media y sus variaciones por tramo, 1 % bajo, p95, p99 y cualquier pausa perceptible. Objetivo propuesto en cada tramo de Intel UHD a 720p con escala 0,60, al menos 30 FPS de media, 24 FPS en el 1 % bajo y p95 de hasta 41,7 ms. La comparación numérica requiere revisar los datos del adaptador, estabilidad y condiciones reales.

## Prueba de juego

- En **OVERDRIVE / El Passeig**, hacer una vuelta en seco y otra con L antes de salir. WASD mueve, espacio derrapa, Mayús activa nitro. Tab alterna carrera y huida, R reinicia, V reduce movimiento y vibración, Esc vuelve al inicio. En mando probar stick, gatillos, A/B, Y, Back y Start. Comprobar si se entiende el sentido de las puertas sin ayuda, si se puede corregir el derrape y si la patrulla da tiempo a reaccionar.
- En **Historia**, seguir [La consigna](VERTICAL_SLICE.md). Usar E para interactuar, H para el local, J para el teléfono, C dos veces para la cabina y P para guardar y continuar. Evitar R durante la ruta de campaña, pues cancela el tramo. Cerrar y recargar después de una entrega. Revisar cámara, pies en marcha, lectura del mapa y HUD, motor, pasos, voces o textos, impactos y mezcla en altavoces y auriculares. Repetir tres veces incluyendo lluvia y noche. Cambiar entre castellano y catalán.
- Verificar por separado los giros en 14, 16 y 17 y el cruce al sur del objetivo de 33 y 56, cerca de X −17, Z −63. Observar si el tráfico deja paso al retroceder y si se puede rodear a pie. Probar también un vehículo averiado. A pie junto al contacto, antes del trayecto, usar J y pedir coche. Anotar las esperas, los reintentos y si el indicador explica la solución.
- En exploración libre, cuando aparezca el incidente amarillo de emergencias, acercarse a 8 m y usar Y. Confirmar que el texto explica la ayuda, se suman 125 CR una vez y la sirena se apaga al cerrar el evento. Registrar si se distingue el incidente mientras se conduce.
- Para certificar un dispositivo táctil, probar dos dedos, soltar a la vez, redimensionar los controles y volver del teléfono. Para Deck, probar suspensión, reanudación, legibilidad y mando sin teclado. Completar al menos 30 minutos de uso continuo por plataforma. Detener ante pérdida de datos, bloqueo o malestar.

## Registro por sesión

| Campo | Resultado humano |
|---|---|
| Fecha, identificador, SHA y dispositivo | Pendiente |
| SO, CPU, GPU, controlador, RAM, resolución, escala y perfil | Pendiente |
| Entrada, salida de audio, idioma y opciones de confort | Pendiente |
| Ruta, tiempo real, clima, vueltas, fallos y reintentos | Pendiente |
| FPS, 1 % bajo, p95/p99, memoria y ficheros asociados | Pendiente |
| Control, diversión, justicia de la persecución, legibilidad y sonido | Pendiente |
| Defectos, pasos exactos, resultado esperado y observado, capturas | Pendiente |
| Decisión de aceptación y motivo | Pendiente |

Guardar cada ficha con sus registros sin datos personales. Un fallo reproducible de progreso, pérdida de partida o cierre inesperado exige corrección y repetición antes de aceptar.

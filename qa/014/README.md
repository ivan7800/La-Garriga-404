# Alpha 0.14 · Gameplay Revolution

Código de juego `395306d`, base `90f29ad`, Godot 4.8 estable, Linux x86_64. Se conserva el formato de los perfiles. Las pruebas sin pantalla usan un directorio temporal por ejecución. Los resultados de la edición anterior permanecen en qa/omega y qa/routes.

## Cambios que se pueden probar

- Abrir OVERDRIVE y alternar carrera y huida. En seco y en mojado comparar el apoyo al cambiar de dirección y la frenada después de un impacto. La suspensión amortiguada redistribuye la carga de las cuatro ruedas, limita el agarre del siguiente paso y mueve la carrocería. El chasis sigue sobre un plano. Durante la frenada de servicio influye la carga por eje. El freno de mano acusa el daño trasero.
- La cámara acompaña la trayectoria con retraso angular, anticipación de velocidad y un impulso breve en impactos. Se reutilizan diez partículas y una fuente de sonido por impacto. V activa el modo de confort y M silencia. Se conservan el tamaño táctil ajustable y los perfiles. El motor modula el volumen con velocidad y nitro y conserva el tono según las RPM.
- En el capítulo 5, atender al aviso de ataque, cubrirse y encadenar golpes. Una pulsación durante los últimos 100 ms de recuperación puede iniciar el golpe siguiente una sola vez. Las animaciones alternan el brazo, rotan el torso y mantienen el brazo opuesto en guardia. Interrumpir la línea de visión retrasa el ataque. Para detener al jugador, la policía necesita una unidad cercana que también lo vea.
- Las zancadas dependen del desplazamiento. Los peatones cambian de paso bajo lluvia o al huir. El tráfico toma una instantánea de las posiciones y frena progresivamente con el vehículo precedente. Se mantienen los incidentes y horarios existentes. No se habilitan barrios, misiones ni modos nuevos.
- El incidente dinámico de emergencias ahora acepta ayuda durante exploración libre. Al acercarse a 8 m aparece la interacción, se puede cerrar el incidente y recibir 125 CR una vez. La sirena generada se atenúa con la distancia y cesa al resolver el evento. No cuenta como encargo ni cambia la campaña.

## Diagnóstico de rutas

El detector se mantiene en 1,8 segundos sin avanzar un metro. Los [176 avisos de la base](routes/notices.csv) forman 92 grupos usando el mismo tramo, hasta 15 segundos entre avisos consecutivos y hasta diez metros de separación. Había 88 contactos estáticos, 47 con cuerpos animables, 10 con personajes y 31 sin contacto lateral en el instante observado. El tipo de cuerpo permite localizar el obstáculo, pero por sí solo no identifica un defecto del mapa.

| Caso | Observación | Cambio y verificación |
|---|---|---|
| Juego, tráfico | Los coches miraban al centro de la curva desde el carril desplazado. El error angular mediano rondaba 16,51 grados | Orientación según la tangente local. Mediana inferior a 0,001 grados en las tres pasadas de la prueba de población |
| Piloto, maniobras | Al invertir una ruta tras una parada podía intentar un giro entero en poco espacio | Mantener la marcha atrás mientras el carril siga alineado y anticipar curvas. Continúan activas colisión y asistencia |
| Interacción entre piloto y tráfico | La primera variante [se atascó en el 59](routes/interrupted-59.log) y [en el 68 preparado](routes/failed-68.log). Alternaba destinos cada dos intentos sin liberar el coche | Se recuperó el margen de seguridad alrededor del jugador y se espaciaron los desvíos. [58–60](routes/58-60.log) dio 9 avisos. [66–68](routes/66-68.log) pasó de [22](routes/control-66-68.log) a 4 en perfil preparado. La última prueba tardó 1419,7 s simulados, por lo que menos avisos no implica menor duración |
| Piloto, combate | [La prueba inicial](slice-before.log) agotó 900 s en el capítulo 5. Con salud baja el piloto intentaba curarse en cada paso y dejaba de golpear | Se independizaron las entradas. [Tres perfiles](slice.log) completaron los diez capítulos, alerta y recarga en 690,4 s simulados cada uno |

## Mediciones y regresión

[Pruebas de conducción, perfiles, contactos y guardados](omega.log). A 28 m/s, la distancia de frenado simulada sin daños fue 28,76 m. Con daño frontal fue 38,62 m, con daño lateral 32,49 m y con freno de mano y daño trasero 47,09 m. La [prueba de respuesta](feedback.log) comprueba señales y estados internos. Falta valorar el sonido y el manejo en equipo físico.

La regresión de esta interacción ejecutó 498 comprobaciones de campaña y 25/25 de guardado, 42/42 de conducción, contactos, móvil y piloto aislado mediante `qa/omega.sh`. Esto verifica reglas y estados con Godot, no la recepción humana de la señal acústica ni el rendimiento de GPU física.

El coste mediano de population.advance en la prueba aislada pasó de [701 µs](measure-before.log) a [373 µs](measure.log). El p95 mediano pasó de 843 a 481 µs. Se descartaron 120 pasos y se midieron tres lotes de 1200 pasos con dt de 1/60. Máquina compartida, sin renderizado. La carga simultánea de otros ensayos varía. No se infieren FPS ni cumplimiento de los objetivos físicos. La prueba de tráfico contiene cinco situaciones de seguimiento preparadas.

Desde la raíz, tras importar con Godot 4.8 y precalcular los sectores según QA-404.md, ejecutar con GODOT apuntando al binario local.

```bash
bash qa/omega.sh
bash qa/slice.sh
bash qa/endings.sh
bash qa/routes-404.sh
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path premium-godot --fixed-fps 60 -s "$PWD/qa/014/measure.gd"
python3 qa/014/routes/classify.py
python3 qa/014/routes/classify.py --current
python3 -B qa/014/audit.py
```

Los registros de consola y las sumas de los ZIP locales se conservan para comparar revisiones. Los archivos que publique GitHub Actions se construyen por separado y tienen su propio manifiesto. La revisión de cámara, ergonomía, mezcla, Windows nativo e Intel UHD física requiere la [prueba humana](../../HUMAN_PLAYTEST.md).

## Resultado de la repetición completa

[80 de 80](routes/full.log) desde perfil vacío en 20 610,4 segundos simulados frente a 20 681,7 en la base. [172 avisos en 54 grupos](routes/current.csv) frente a 176 en 92 grupos. Los contactos estáticos bajan de 88 a 58, los de personajes de 10 a 0 y los avisos sin contacto lateral de 31 a 17. **Los contactos con cuerpos animables suben de 47 a 97.** Investigar la cesión de paso en 72, 50 y 69, que concentran 46 avisos. No se pueden atribuir los 97 casos al tráfico sin registrar además el identificador de cada cuerpo. G1 sigue abierta.

El recorrido largo se lanzó antes de acortar el sonido de impacto y de separar la orden de curación de la de ataque del piloto. La ejecución inicial de historia también precede al último ajuste de esa entrada. Estas pruebas no certifican el binario final. Se verificaron los cinco desenlaces en cinco rutas de 45 capítulos y 3697,4 segundos simulados cada una. La última prueba integrada de diez capítulos incluye la corrección del combate. Sobre la exportación de Linux se repitieron 490 comprobaciones y 94 vueltas en 1817,67 s simulados, sin pantalla. Chromium con SwiftShader confirmó cambio entre modos, retorno al menú, inicio y teléfono táctil. [Carrera](web-race.png) · [Huida](web-chase.png) · [Campaña](play.png).

## Diagnóstico adicional del encargo 72

En una [repetición preparada del encargo 72](routes/72-lane-diagnosis.log) con Godot 4.8, el piloto terminó en 358,4 s con 18 avisos. Los 18 correspondían al mismo vehículo de tráfico detenido en X −124,54, Z 151,16 mientras el conductor automático insistía cerca de X −126,7, Z 147,2. El tráfico miraba hacia Z decreciente y tenía velocidad cero; el semáforo alternó durante el bloqueo. Se añadió al registro del piloto la identidad, posición, velocidad, desplazamiento y orientación del cuerpo para clasificar futuras pasadas. El recorrido consecutivo anterior también registró 18 avisos en el encargo 72, aunque ambos perfiles parten de estados de tráfico distintos.

La población ahora solo frena por un obstáculo situado dentro del carril y desplaza el tráfico ante un coche que viene de frente solo si se acerca a ese carril. El ejemplo del 72 no mejoró con ese filtro: la causa de sus 18 avisos requiere revisar la maniobra del conductor automático frente al vehículo detenido. La prueba aislada de seguimiento y ocupación lateral pasó 10/10; faltan la repetición consecutiva y la evaluación a mano antes de cerrar G1.

El piloto revisado detecta cuando está retrocediendo hacia un coche que lo sigue y gira hacia delante para recuperar espacio. En el [mismo perfil preparado del 72](routes/72-recovery-after.log) pasó de 18 avisos y 358,4 s a 4 avisos y 347,6 s. Los [encargos 69–72](routes/69-72-recovery.log) terminaron consecutivamente en 1217,5 s simulados con 19 avisos en total. El [encargo 50](routes/50-recovery-check.log) terminó por separado en 157,3 s con 11 avisos. El registro de contactos también evita consultar vehículos dentro de cuerpos estáticos. La mejora se limita al piloto de QA; la aceptación de G1 aún requiere la ruta completa y manejo humano.

# El Passeig · La consigna

La [repetición 0.14](qa/014/slice.log) terminó tres veces en 690,4 segundos simulados tras separar la curación del golpe en el conductor de prueba. Ver el [intento fallido](qa/014/slice-before.log). Los datos inferiores corresponden a la versión inicial.


**Estado de G5** — Implementación parcial con recorrido automático verificado. Falta la aceptación de una persona y la prueba en equipo real.

Se conserva el tramo de 300 m de El Passeig. La misión inicial de Historia es La consigna. Para probar también el coche y la primera huida, la ruta automática continúa hasta completar el capítulo 10. Se usa el mapa, el protagonista, el tráfico, los interiores, la interfaz y el audio de la campaña. El piloto OVERDRIVE comparte el escenario y usa una sesión independiente con tres coches, seis controles y unos 266 m entre salida y meta. No sustituye a la persecución de la historia.

## Recorrido

1. Abrir un perfil vacío, seleccionar Historia desde J y recorrer a pie el objetivo desde El Passeig. Al llegar al café abierto entrar con H, pedir servicio con E y salir con H.
2. Seguir las marcas, usar la asistencia al llegar a un contacto si se precisa, entrar al coche y cambiar la cámara dos veces con C en marcha. Observar los espejos, la distancia de lectura y la visibilidad al girar.
3. Completar la entrega, el tramo cronometrado, el combate y la elección. Continuar hasta la primera huida. Perder la alerta y comprobar la confirmación de entrega.
4. Guardar desde pausa, volver a abrir y cotejar parada, saldo, decisiones y modo. Repetir con lluvia y de noche mediante los ambientes del paseo si el clima no ha cambiado. Verificar maniobra y cámara en ambas direcciones.
5. En una sesión aparte, abrir OVERDRIVE desde inicio, hacer una carrera y una huida con Tab, repetir en mojado con L antes de arrancar y volver con Esc. Revisar la integridad de la campaña y los tiempos por modalidad.

La ventana de 10 a 15 minutos es una referencia de diseño para la prueba. Si un jugador tarda más, registrar el punto alcanzado y el tiempo real hasta terminar. No acelerar, saltar ni abreviar manualmente la historia para cumplirla.

## Repetición automática

En Linux con Godot 4.8, tras preparar sectores según [QA-404](QA-404.md), ejecutar `bash qa/slice.sh`. Tres perfiles nuevos, preset 1, sectores precalculados, sin pantalla, simulación a 20 Hz. Los registros [1](qa/omega/slice-1.log), [2](qa/omega/slice-2.log) y [3](qa/omega/slice-3.log) dieron 707,3 s simulados cada uno. El determinismo en este equipo no equivale a tres pruebas humanas.

El primer intento [falló en la detección de cabina](qa/omega/slice-before.log). El conductor de prueba ahora envía la entrada en el paso de física durante la marcha. Se comprueba caminar, velocidad del vehículo, cámara interior visible, servicio con efecto, alerta, humedad, hora, HUD, reproducción del motor y recarga tras reconstruir la escena. El guion invoca también acciones del juego directamente, como interactuar, guardar y pulsar la opción de diálogo. No coloca al jugador en los destinos. Hay un aviso de contacto a pie en el capítulo 1 y otro de falta de avance sin colisión identificada en el 4 en cada pasada. Las mediciones no detectan por sí solas recorte de cámara, deslizamiento de pies, inteligibilidad del sonido o diversión.

## Comparación visual reproducible

Con X11, la misma cámara inicial de la visita, escala y perfil 1, usar una carpeta vacía por revisión. Imágenes originales de Godot, 1180 × 663. El comando usa la versión de escritorio del motor y un perfil aislado.

```bash
out=$(mktemp -d)
LG_CAPTURE="$out/base.png" XDG_DATA_HOME="$out" "${GODOT:-godot}" --path premium-godot --audio-driver Dummy -- --capture-qa
bash qa/omega/compare.sh
```

El segundo comando comprueba con ImageMagick las parejas archivadas, independientes de la resolución de la máquina que lo ejecuta. Si el error absoluto medio normalizado supera 0,02 o cambia el tamaño se exige revisar el par. Es un umbral de revisión propuesto para tolerar animación y clima. Un valor bajo puede ocultar un fallo local y no demuestra mejora estética.

| Ambiente | Base | Integración | MAE |
|---|---|---|---|
| Mediodía | [Antes](qa/omega/images/before.png) | [Después](qa/omega/images/after.png) | 0,00834 |
| Lluvia | [Antes](qa/omega/images/before-rain.png) | [Después](qa/omega/images/pilot-rain.png) | 0,01335 |
| Noche | [Antes](qa/omega/images/before-night.png) | [Después](qa/omega/images/pilot-night.png) | 0,00235 |
| Atardecer | [Antes](qa/omega/images/before-sunset.png) | [Después](qa/omega/images/pilot-sunset.png) | 0,00260 |

Otras vistas independientes — [Cabina](qa/omega/images/cockpit.png) · [Local](qa/omega/images/room0.png) · [Carrera](qa/omega/images/race.png) · [Huida](qa/omega/images/chase.png) · [Menú web](qa/omega/images/menu.png) · [Táctil web](qa/omega/images/play.png).

Las capturas de la campaña permiten vigilar regresiones. El trazado de competición se añadió durante esta iteración y carece de equivalente previo. Quedan zonas con poco detalle y geometría simplificada alrededor de la calzada. Revisar la lectura de las puertas en movimiento y el entorno de la bifurcación antes de extender el tratamiento visual.

## Comprobación táctil en la web

En Chromium con SwiftShader a 1280 × 720, la [primera captura de huida](qa/omega/images/web-chase-before.png) mostró recuadros en lugar de flechas y del símbolo de freno. La entrada funcionaba y el fallo se vio al revisar la imagen. Se mantienen los identificadores internos de los botones y se dibujan las leyendas con caracteres de la fuente incluida. El piloto sigue aceptando dos toques y el ajuste de tamaño. Capturas de la compilación 187f9c0 con etiquetas corregidas en [carrera](qa/omega/images/web-race.png) y [huida](qa/omega/images/web-chase.png). El [registro](qa/omega/web-pilot.log) confirma la vuelta a inicio. Este ensayo con emulación táctil deja pendiente la valoración ergonómica en teléfono.

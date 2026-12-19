# La Garriga Vice 404 · Living City Alpha 0.5

[Portada](https://ivan7800.github.io/La-Garriga-404/) · [Godot Web](https://ivan7800.github.io/La-Garriga-404/premium/) · [Windows x64](https://ivan7800.github.io/La-Garriga-404/downloads/Windows.zip) · [Linux x64](https://ivan7800.github.io/La-Garriga-404/downloads/Linux.zip) · [Clásico RC4.2](https://ivan7800.github.io/La-Garriga-404/classic/)

## Empezar

En navegador se requiere WebGL 2. Haz clic en el juego para capturar el ratón y activar el audio. En escritorio extrae el ZIP entero y ejecuta LaGarriga.exe o LaGarriga.x86_64 junto a su archivo PCK. En Linux usa `chmod +x LaGarriga.x86_64` si hace falta. Los paquetes son de prueba y carecen de firma. La edición clásica conserva la interfaz táctil y su propia partida.

Para trabajar con las fuentes abre project.godot con Godot 4.8 y pulsa F5, o ejecuta `godot --path premium-godot` desde la raíz del repositorio.

| Teclado | Mando | Acción |
|---|---|---|
| WASD o flechas | Stick izquierdo | Andar, acelerar, dar marcha atrás y girar |
| Ratón | Stick derecho | Mirar a pie |
| E | Y | Entrar, salir o utilizar el servicio interior |
| H | Cruceta arriba | Entrar y salir de un local, repostar parado |
| Shift | LB | Correr |
| Espacio | A | Saltar o frenar |
| F | B | Reparar en T |
| G | RB | Cambiar de coche en G tras completar Fúria |
| C | X | Cambiar distancia de cámara |
| R | Back | Volver a El Passeig y cancelar la huida |
| P | Start | Pausar y reanudar |
| M | Cruceta abajo | Silenciar o activar sonido |
| Esc | — | Soltar o capturar ratón |

## Recorrido

1. Sube al Turó GT. Conduce a Plaça del Silenci, detente, baja y haz la entrega a pie. Cobras 450 CR.
2. Recoge el sobre en El Passeig (+100 CR) y aparca en Carrer de Caselles (+650 CR).
3. **Fúria**. Sube al deportivo rojo de El Passeig, despista a la patrulla y aparca en G. Cobras 900 CR y desbloqueas el Fúria RS.
4. **Alijo**. Orienta el coche al norte antes de parar en el depósito. Lleva la carga a Plaça del Silenci tras escapar. Cobras 1400 CR.
5. **Ruta del Vallès**. Aparca en las tres paradas indicadas, junto a la estación, el Congost y el polígono. Recibes 500, 700 y 1100 CR. El café mejora el esprint durante dos minutos, la tienda cambia la chaqueta y la estación de servicio repara y reposta. Son servicios gratuitos. Los tres interiores comparten una sala instanciada.

Sigue el anillo dorado. Para entregar detén el coche a menos de 4,5 m del destino. La ruta amarilla es orientativa. A pie puedes abordar los 12 vehículos del tráfico a menos de 3,7 m salvo durante el robo de misión o el traslado del alijo. Solo se controla uno a la vez. Al cambiarlo o recuperar la posición, vuelve al circuito. El garaje conserva los dos modelos de campaña.

Los golpes fuertes causan daños y elevan la alerta durante una persecución. Hay tres niveles y una segunda patrulla desde el nivel dos. Mantén más de 16 m durante 1,5 s para escapar. Si una patrulla permanece a menos de 5 m durante 1,8 s te detiene. La lluvia alarga la frenada. Con el depósito agotado se puede seguir a velocidad reducida. Un día dura 12 minutos y el tiempo cambia cada 90 segundos.

## Guardado

Cada cobro alterna entre user://progress0.json y user://progress1.json en LaGarrigaVice404-Premium. Se recupera el último punto válido, incluidos los guardados de las alfas 0.3 y 0.4. Vuelves a El Passeig. Daños, combustible, ropa, hora y trayectos parciales solo duran la sesión. Las ediciones de navegador y escritorio no sincronizan guardados. Para empezar de cero en escritorio, cierra el juego y mueve ambos archivos a una carpeta de respaldo.

## Datos y limitaciones

El distrito mide 1180 × 1445 m. Incluye 1934 tramos de carretera, 1393 caminos, 1376 huellas de edificio, 26 tramos ferroviarios y 18 polígonos de agua. Cartografía © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0. Véase [ATTRIBUTION.md](../ATTRIBUTION.md). Desde la raíz, `python3 premium-godot/prepare_map.py` y `python3 premium-godot/prepare_routes.py` regeneran los datos desde src/map-data.mjs. Los identificadores industriales proceden de las etiquetas building=industrial de la captura OSM. Las fachadas, el andén y los negocios son interpretaciones originales.

El terreno es plano, el río es visual y la estación es decorativa. Las 12 rutas de tráfico y los 22 peatones se concentran en el centro. La policía y la guía de conducción utilizan la red de calles en ambos sentidos, sin restricciones de giro ni semáforos. La captura usa proximidad y no hay colisión física con las patrullas. Las ruedas carecen de suspensión simulada.

## Verificación

Ejecuta `godot --headless --path premium-godot -- --self-test`. El registro QA-ALPHA-0.5.txt documenta las comprobaciones locales. El primer encargo se recorre con entradas físicas simuladas. El segundo y las paradas del Vallès se comprueban en posiciones preparadas. Fúria y Alijo se conducen con entradas simuladas desde puntos de prueba. Se comprueba la conectividad de la red hacia cada parada. Las pruebas utilizan archivos de guardado separados.

El flujo de Pages ejecuta export.sh con Godot 4.8 y plantillas oficiales verificadas. Prueba las fuentes, el paquete Linux, una captura con renderizado por software y la carga del juego web. La ejecución en Windows, el mando físico, el audio real y el rendimiento en equipos de usuario requieren comprobación adicional. Inspección directa de las fuentes, sin ejecutar REA.

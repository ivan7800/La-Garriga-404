# LA GARRIGA VICE — 404 · Premium 0.1.0-alpha

Primera sección jugable **nativa** e independiente de la web. Directorio experimental: no sustituye index.html, guardados ni versión RC4.2. Juego original de mundo abierto urbano, con vehículos, personajes y arquitectura procedurales propios.

## Ejecutar
1. Instalar Godot 4.8 (o abrir en esa versión; otras versiones no se han probado).
2. Importar `premium-godot/project.godot` en Godot y pulsar F6/F5 (F5 ejecuta el proyecto).
3. En terminal: `godot --path premium-godot`.

No se necesitan plugins, descargas de modelos ni conexión durante el juego. La edición aún se distribuye como código fuente; no se han exportado ejecutables.

## Controles
- WASD o flechas / stick izquierdo: desplazamiento o conducción.
- E / Y: entrar al deportivo cuando estés cerca o salir si estás detenido y tienes espacio lateral.
- Shift / LB: correr. Espacio / A: salto a pie, freno al conducir.
- C / X: alternar distancias de cámara. Ratón: girar cámara a pie. Esc: liberar o capturar ratón.
- R / Back: recuperar personaje y coche en el punto inicial. Si se completó el encargo conserva su recompensa durante la sesión.
- Un encargo guía al jugador de El Passeig a Plaça del Silenci; tras aparcar y entregar a pie, libertad de exploración.

## Datos
Distrito central rectangular de 440 × 480 metros (0,211 km²), con 492 tramos de carretera, 573 caminos, 442 huellas de edificio, 22 áreas y 59 ubicaciones de árboles; la geometría cercana al límite puede extenderse fuera del rectángulo jugable. Ocho lugares de referencia proceden del mapa, no son modelos arquitectónicos exactos. Mapa local derivado de `src/map-data.mjs` (blob 2356c30bd1e8fd4da572b8024e07c864b6730827). Regeneración: `python3 premium-godot/prepare_map.py` desde el repositorio. La cartografía © OpenStreetMap contributors, ODbL 1.0, ver https://www.openstreetmap.org/copyright y `../ATTRIBUTION.md`; se publica tanto la transformación reproducible como los datos derivados. Modelos y texturas procedurales originales. Alturas estimadas, terreno plano y fachadas aproximadas. No se utiliza la dirección personal del usuario.

## Arquitectura
- `main.gd`: jugador, conducción cinemática, cámara, interacción segura y misión.
- `city.gd`: mallas agrupadas, colisiones y decoración procedural.
- `hud.gd`: objetivo, calle más cercana, velocidad, créditos y minimapa.
- `data/city.json`: extracto compacto de cartografía reproducible.
- `prepare_map.py`: transforma coordenadas del snapshot existente.

## Validación reproducible
`godot --headless --path premium-godot -- --self-test`

Resultado local: 17/17 comprobaciones en Godot 4.8. Se completa el encargo usando movimiento físico simulado, sin teletransportes entre sus hitos (la prueba de borde sí coloca al personaje cerca del límite). Headless no acredita renderizado, usabilidad humana, mando físico ni rendimiento real. No se ha ejecutado REA: CLI no disponible en este entorno; el código fuente del proyecto permite inspección directa.

## Fase siguiente
1. Aceptación gráfica real en Windows y Linux, exportación y calibración de cámara.
2. Modelos originales mejores, animación esquelética y física de ruedas con suspensión.
3. Tráfico, peatones, más coches, interiores y guardados.
4. Campaña, policía, economía y ampliación progresiva del territorio.

No es una versión GOLD ni una recreación exacta de GTA: comparte el género, no el código, niveles, personajes ni activos de otro juego. El objetivo es una experiencia local original y mantener intacta la web existente.

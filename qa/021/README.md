# Alpha 0.21 — Authenticity & Performance | QA provisional, NO PUBLICAR

## Evidencia local y limitaciones

- Godot 4.8 estable, Linux headless, caché de sectores horneada, datos de usuario temporales.
- Alpha 0.14: código 8e7d1d4f83d62775d393cb1321349ea93a4cb697. Alpha 0.20: código de juego idéntico al commit publicado 1bfa70821e869bad06720fe27ff579312b9f5280 (copia local b9b6a24, diferencias sólo en workflow). La rama candidata mantiene motor, datos, campaña y directorio de guardados.
- En navegador remoto, la publicación 0.20 mostró el portal, pero el lanzamiento fue bloqueado por WebGL2; no se observó gameplay. El Chromium del entorno local carece de binario y no existen plantillas de exportación web. No se asignan FPS ni tiempos de WebAssembly como si se hubieran medido.
- `local-measurements.json`: tres ejecuciones por versión con 150 pasos por ejecución, mediana de arranque de ciudad, p95 y máximo de streaming (microbenchmark CPU sin render). No equivalen al tiempo de carga de la página ni a FPS. PCK generado realmente vía export-pack Web, sin WASM. Los máximos de 0.21 y arranque de ciudad son peores que 0.20 en esta muestra. No supera el control de rendimiento; se requiere iteración y prueba con GPU.
- Arte y mapa base iguales. 0.14 y 0.20 mantienen los mismos perfiles y renderizador de compatibilidad; no hay evidencia de rebaja de escala entre ambas (ambas 60% en Web), aunque se añadieron funcionalidades y materiales. La captura histórica 0.14 está en qa/014/web-chase.png; no sustituye una comparativa visual reciente.
- La 0.21 mantiene el perfil Web ligero (ID 7), añade Web equilibrado (ID 8) con inicio al 60% y distancia 195 m; sólo con margen sostenido incrementa resolución hasta 85% y distancia hasta 285 m. La escala adaptativa es configurable. Renderizado aún no validado.
- La geometría original no colisionante de Casa Barbey y Torre Iris se ubica en las huellas OSM 920965566 y 920965567. Siluetas y paletas son aproximaciones artísticas, no reproducciones topográficas exactas. No se altera ningún polígono, vial, colisión ni coordenada de misión.
- Referencias geográficas: [turismo municipal](https://visitalagarriga.cat/es/sitios-de-interes/isla-raspall), [Centre de Documentació Històrica, La Garriga vacaciones modernistas](https://www.cdh.lagarriga.cat/sites/default/files/estudis_i_treballs/migrat/2_La_Garriga_vacaciones_modernistas.pdf#page=3). La publicación municipal identifica el conjunto de cuatro casas; la candidata mejora dos, no pretende reconstruir toda la manzana.
- Caché: se permite reutilizar la caché HTTP únicamente para ficheros protegidos por SHA-256; si falla, se repite con reload. No se elimina el control de coherencia ni se activa una actualización incompleta. Carga progresiva de mallas de fachada, no descarga progresiva del PCK monolítico.

## QA ejecutado

- Node: 48/48.
- Godot self-test: 501/501.
- OMEGA: guardados 25/25, conducción 42/42, modos, feedback, tráfico 10/10, contactos, móvil, seis vueltas piloto.
- Regresión Casa del Pont: superada (qa/020/pont.gd).
- Streaming y perfiles: tres ejecuciones sin errores, incluye conservación de ID 7, ID 8, rechazo de ID inválido y drenado de cola.
- La comparación de navegador de `compare.sh` exporta los 3 snapshots con el mismo Godot, Chromium software y perfil simulado 20 Mbit/s, 40 ms; separa descarga HTTP fría y caliente, capturas de menú/juego, bytes por recurso y latencia de frames RAF (proxy, no FPS GPU). `smoke.cjs` mide además caché PWA, arranque y offline. Los resultados se guardan como artefactos de PR; pendiente su ejecución.

## Gate OMEGA

Sin autorización de publicación. Bloquean: prueba visual real en las tres versiones, WebAssembly y tiempos de red, comparación fria/caliente, ausencia de regresión gráfica/rendimiento en GPU física, y aceptación humana de realismo geográfico. No fusionar hasta comprobarlos. CI de borrador no publica Pages.

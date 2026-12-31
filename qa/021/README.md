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

## Actualización: ejecución #85 y candidata 2 (31-12-2026)

La [ejecución #85](https://github.com/ivan7800/La-Garriga-404/actions/runs/52923869283) terminó correctamente en Linux, Windows y benchmark software, sin despliegue. Los artefactos `alpha-021-browser-comparison` contienen capturas y tamaños reales de 0.14/0.20/0.21. En el arranque en frío (WebGL2 SwiftShader, 20 Mbit/s, 40 ms) se observaron 26.097 / 26.125 / 26.282 ms, respectivamente; WASM idéntico de 32.012.415 bytes; PCK de 20.758.756 / 20.981.232 / 20.983.296 bytes. Las tres capturas del mismo punto muestran escenarios casi idénticos y flechas táctiles ilegibles en 0.20 y primera 0.21. La medición RAF de aproximadamente 2,7–2,8 FPS corresponde a software, no es un objetivo de rendimiento en GPU. La PWA de 0.21 arrancó desde caché en 4.945 ms y sin conexión en 4.972 ms, con cero bytes de transferencia para los recursos medidos. La prueba HTTP caliente sin PWA no fue un hit de caché: no confundir con el resultado PWA.

Candidata 2: deja la carga progresiva en la fase de entrada/cambio de calidad, recupera el camino de movimiento probado una vez drenada la cola, añade un único muestreo ligero del atlas (sólo perfil Web equilibrado, se desactiva al bajar resolución bajo 60%), sustituye glifos táctiles no soportados por símbolos ASCII, muestra el punto de interés OSM más cercano y mejora legibilidad de rótulos existentes. El portal espera hasta 35 s por el precache en el primer clic para evitar dos descargas simultáneas; la navegación sigue disponible si no se activa (no cambia el protocolo de actualizaciones). Se prueba el clic inmediato en Chromium. El tamaño WASM no se ha reducido; no se ha cambiado motor.

Mediciones locales posteriores, tres repeticiones intercaladas, tras separar el drenado inicial: mediana arranque + drenado 0.70 s frente a 0.90 s, P95 de recorrido 1.36 ms frente a 1.58 ms; peor tiempo mediano 10.52 ms frente a 8.27 ms. Hay mejora en los indicadores centrales, pero no se ha eliminado la regresión de picos. No afirmar aceleración de carga web hasta nueva CI. `run85-evidence.json` conserva los datos y las limitaciones. No publicar.

El harness de la candidata 2 añade servidor HTTP local con frescura explícita de una hora para recursos de URLs separadas por versión; mide un escenario controlado, no la política de GitHub Pages. Verifica transferencia cero de WASM/PCK en caliente y aumento del tamaño combinado inferior o igual al 1% frente a 0.20. QA local de la candidata 2: 48/48 Node, 501/501 Godot, OMEGA completo y Casa del Pont superados.

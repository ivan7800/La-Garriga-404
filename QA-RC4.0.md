# OMEGA-404 · RC4.0 Urban Life — Controls Preview
18/12/2026 — corrección prioritaria sobre RC3.

## Incidencia
El usuario detectó izquierda/derecha invertidas. El vector frontal para una orientación h es (sin(h), cos(h)). El eje de pantalla derecha de la cámara es (-cos(h), sin(h)). Incrementar h gira hacia pantalla izquierda; RC3 incrementaba h con D. Se unifica el giro en conducción y paseo. La inversión de la rotación de la carrocería en marcha atrás es intencionada y se verifica por separado.

## Evidencia
- 5/6 pruebas específicas de dirección fallaron en RC3; tras corregirlo, las 6 pasaron.
- Suite ampliada: 43/43 pruebas Node superadas (31 de RC3 y 12 nuevas; smoke DOM/WebGL extendido dentro de las 31). Se comprueba signo de giro y desplazamiento relativo a cámara en cinco orientaciones y seis coches, marcha atrás, parada, comandos opuestos, aceleración/freno, paseo, colisiones, flechas y Shift, fuentes simultáneas, táctil y mando estándar simulado.
- El smoke del HTML generado comprueba teclado y táctil en los listeners reales del bundle, las tres vistas, giro a pie, menú del mando y el contenido anterior.
- El archivo de entrada de Pages es idéntico al HTML autónomo compilado (cmp).
- GitHub Actions ejecuta compilación y toda la suite antes de desplegar; consultar la ejecución del commit correspondiente.
- No se cambia cartografía, flota, misiones ni clave de guardado local RC3.

## Aceptación física pendiente
Chromium local no tiene binario funcional y el navegador remoto previo no disponía de WebGL. El smoke es simulado; no equivale a partida real. Probar en PC acelerando con W/↑: A/← debe dirigir a la izquierda; D/→ a la derecha (repetir en las tres cámaras). Repetir a pie y marcha atrás. Probar simultaneidad de teclado, móvil multitáctil y mando físico. No se certifica GOLD.

Ver evidencia/QA-RC4.0-TESTS.txt y QA-RC3.md. Esta revisión es el inicio de RC4; las ampliaciones de vida urbana están pendientes.

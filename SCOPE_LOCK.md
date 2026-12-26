# Alcance congelado
Obligatorio para 1.0: conservar el mundo y sistemas de Alpha 0.13.1, 45 capítulos, 80 encargos, cinco finales y compatibilidad de partidas. Exigir los controles de estabilidad, arte, rendimiento, jugabilidad, accesibilidad, idiomas, distribución y aceptación física de G0–G11. La matriz ACCEPTANCE_GATES.md rige la entrega. Carrera y huida son pilotos aislados. Sin barrios ni misiones nuevas. Arena, repetición y otros modos opcionales quedan aplazados hasta aceptación. Sin doblaje sin autorización.

## Matriz de requisitos

La clasificación indica cuándo se puede dar por aceptado el trabajo. Las dependencias y las pruebas de cada puerta se detallan en [ACCEPTANCE_GATES.md](ACCEPTANCE_GATES.md). Una dependencia externa conserva su obligatoriedad.

| Ámbito del documento | Clase | Estado actual y evidencia para aceptar |
|---|---|---|
| 1–4, 24–28 · núcleo, auditoría y continuidad | Obligatorio | G0 verificado. Mantener el inventario, las versiones y los fallos por lote en DEVELOPMENT-STATE-404.json |
| 5–6, 18 · rendimiento, estabilidad y recuperación | Obligatorio | G1–G2. Pasan recuperación y recorridos. Faltan cruces con tráfico variable, rendimiento y comparativa de renderizadores en equipos compatibles |
| 7–8, 14 · imagen, personajes, animación y clima | Obligatorio | G3–G6. Hay cuatro ambientes y piezas animadas. Revisar siluetas, cabina, pies, cámara, LOD, continuidad visual y coste en el piloto antes de ampliar |
| 9–11, 29 A–E y G · conducción, mundo y policía | Obligatorio | G4–G5. Se conserva la física de historia. Carrera y huida aisladas con pruebas de control, atribución, daños, puntuación e IA. Faltan sensaciones físicas y ensayos complejos de tráfico y colisiones |
| 12–13 · historia, decisiones, economía e interiores | Obligatorio | G7. Conservar 45 capítulos, 80 encargos, cinco finales y 35 locales. Las rutas pasan. Revisar balance, coherencia, horarios, interiores y duración con personas |
| 15–17 · sonido, interfaz, idiomas y accesibilidad | Obligatorio | G4 y G8. Señales de audio y controles parcialmente probados. Validar mezcla, sincronía, comprensión, contraste y navegación completa en ambos idiomas |
| 19–23 · QA, distribución, licencias y publicación | Obligatorio | G9–G11. Comprobar el mismo código en todos los paquetes, instalación, desinstalación, plataformas declaradas y CI. Publicación bloqueada sin permiso explícito |
| 29 F · modos adicionales y repetición | Aplazable | Requiere G5 y regresión por sector. No se presupone que una puntuación de derrape sea un modo propio |
| 29 H · análisis opcional | No aplicable al binario de terceros | REA ausente. Se revisó el código propio. Ninguna instalación externa forma parte de este lote |

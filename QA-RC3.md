# QA RC3 Preview – OMEGA-404
18/12/2026

| Criterio | Resultado | Evidencia |
|---|---|---|
| Integridad RC2 previo | VERIFICADO, 14/14 al descomprimirlo antes de editar; copia original dentro de legacy | paquete anterior |
| Cartografía | VERIFICADO: 10 respuestas XML OSM deduplicadas; 180 nombres, 3.596 vías segmentadas, 2.100 caminos, 1.515 edificios, 195 áreas | OSM-SOURCE.json, fuente XML y mapa derivado |
| Física y colisiones existentes | VERIFICADO por pruebas unitarias, incluyendo spawn y desplazamiento real en El Passeig | QA-RC3-TESTS.txt |
| Grafo, ruta al Ayuntamiento y seis misiones | VERIFICADO en lógica: conectividad, unidireccionalidad, objetivos, éxito/fallo | QA-RC3-TESTS.txt |
| Peatones y tráfico, búsqueda | VERIFICADO en simulación: desplazamiento, aparición de policía, niveles, intercepción/escape; no IA completa | QA-RC3-TESTS.txt |
| Garaje, seis cabinas, personalización | VERIFICADO geometría y lógica; render nativo de cabina; menú y persistencia simulados | QA-RC3-TESTS.txt, RC3-CABINA-NATIVA.jpg |
| Interiores | IMPLEMENTADO; verificado cambio de estado/retorno en DOM simulado; paseo humano pendiente | pruebas bundle |
| Renderer | VERIFICADO shaders compilados en EGL/GLES y 3 vistas nativas renderizadas, error de niebla/precisión detectado y corregido | JPG, tools/render-native.py |
| Suite RC3 | 31/31 (30 lógica/geometría + 1 smoke DOM/WebGL simulado) | evidence/QA-RC3-TESTS.txt |
| Navegador real | BLOQUEADO: wrapper sin binario; Playwright descarga HTTP 403. No se declara test de navegador superado | tests/real-browser.py preparado |
| Cartografía/fidelidad completa | PENDIENTE: validar localmente edificios, anchuras, carriles y puentes; relieve ICGC aún no integrado; modelos de patrimonio interpretados | prueba humana |
| FPS, sonido, mando, táctil, Windows/Linux/iPhone | PENDIENTE de mediciones y uso real | prueba humana |
| Publicación GitHub / GOLD | RC3 candidata para GitHub; no reúne requisitos GOLD | consultar Actions y el estado de Pages |

## Prueba de aceptación en PC
1. Abrir HTML en Chrome/Edge/Firefox con aceleración. Confirmar que el botón inicia, localización El Passeig, mapa y ausencia de errores en consola.
2. Conducir desde El Passeig al centro, usar GPS al Ayuntamiento; controlar cruces estrechos y colisiones; recorrer ambos sentidos cuando el juego permita.
3. Probar seis coches, cabina, personalización y reapertura de sesión.
4. Caminar, entrar/salir, visitar garaje y Club, reanudar estado exterior.
5. Completar las seis misiones; verificar cobro una única vez, fallo por plazo y sanción; probar persecución y pérdida de búsqueda.
6. Comprobar tráfico, peatones, calidad baja/media/alta, clima y audio. Medir FPS/memoria por 20 minutos en Windows 11, Linux Mint y móvil. No publicar como GOLD hasta disponer de evidencias de estas pruebas.

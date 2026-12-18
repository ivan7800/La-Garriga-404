# QA RC2 Preview — OMEGA-404
18/12/2026

| Criterio | Resultado | Evidencia |
|---|---|---|
| Kit RC1 original | VERIFICADO, 88/88 pruebas de módulos conservados | evidence/QA-RC1-REGRESSION.txt |
| Núcleo RC2 y geometría | VERIFICADO, 13 pruebas unitarias | evidence/QA-RC2-TESTS.txt |
| Bundle independiente / interacción | VERIFICADO en DOM y WebGL **simulados**, 1 prueba | evidence/QA-RC2-TESTS.txt |
| Compilación shader y render 3D | VERIFICADO en EGL/GLES nativo con los shaders y geometrías de la preview (no browser) | evidence/*.png, *.jpg |
| Navegador real | BLOQUEADO: wrapper Chromium presente sin binario /usr/lib/chromium/chromium | tests/real-browser.py preparado para ejecución externa |
| Cartografía OSM real | PENDIENTE: importador probado con geometría sintética; no se descargó mapa real | core.test.mjs, IMPORTAR-OSM.md |
| Upstream original integrado | BLOQUEADO: git ls-remote falló por validación de certificado TLS en el entorno restringido; no se deshabilitó la verificación | RC1 original en legacy |
| Juego completo, IA, peatones, policía, interiores, radio | PENDIENTE / fuera de alcance de la preview |
| Sonido, mando físico, táctil, FPS, dispositivos Windows/Linux/iPhone | PENDIENTE de prueba real |
| Publicación / GOLD | NO PUBLICADO; no reúne requisitos GOLD |

Prueba humana prioritaria: abrir HTML en Chrome/Edge/Firefox de Windows 11 o Linux Mint, recorrer una ruta completa sin atravesar edificios, detenerse, salir y volver a entrar, seleccionar seis coches, cambiar cámaras, clima y calidad, recuperar coche, recargar y verificar progresión, importar OSM, verificar consola y FPS. No confundir pruebas de código o render nativo con interacción en navegador.

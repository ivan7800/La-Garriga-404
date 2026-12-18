# LA GARRIGA VICE — 404

**RC4.0 · Urban Life — Controls Preview**

Mundo abierto urbano 3D original ambientado en La Garriga (Barcelona), con cartografía real de OpenStreetMap, coches deportivos y de lujo, cámaras de cabina, garaje, personalización, tráfico, peatones, policía, misiones e interiores prototipo.

## Jugar

[GitHub Pages](https://ivan7800.github.io/La-Garriga-404/) (cuando el despliegue haya finalizado).

También puedes descargar el repositorio y abrir `index.html` directamente en un navegador con WebGL.

## Desarrollo

- `src/`: código fuente modular.
- `data/`: cartografía OSM y sus datos de procedencia en `OSM-SOURCE.json`.
- `tests/`: pruebas de regresión.
- `legacy/`: RC1 y RC2 originales.
- `evidence/`: capturas y evidencia de QA.
- [Guía de juego](LEEME.md) · [QA de RC4.0](QA-RC4.0.md) · [QA de RC3](QA-RC3.md) · [Importar cartografía](IMPORTAR-OSM.md) · [Atribución y licencias](ATTRIBUTION.md).

Node.js 22 recomendado (no requiere instalar dependencias para compilar ni para las pruebas unitarias):

```bash
node build.mjs
cp LA-GARRIGA-VICE-404.html index.html
node --test tests/*.test.mjs
```

En Windows PowerShell, sustituir `cp` por `Copy-Item`.

## Release y próximos pasos

`main` conserva la versión publicable. GitHub Actions recompila y ejecuta las pruebas antes del despliegue de Pages. Para activar Pages por primera vez, seleccionar GitHub Actions en Settings → Pages si no aparece configurado.

RC4.0 inicia Urban Life corrigiendo la dirección e introduciendo controles coherentes para teclado, táctil y mando. Conserva el contenido de RC3 y el progreso guardado en el mismo origen. Sigue siendo una **preview**, no una versión GOLD. Los modelos arquitectónicos son interpretaciones; quedan pendientes la aceptación humana en navegadores y dispositivos físicos, la optimización y la fidelidad al terreno. El objetivo es continuar el desarrollo desde este repositorio.

Datos cartográficos © colaboradores de OpenStreetMap, ODbL 1.0; consultar ATTRIBUTION.md.

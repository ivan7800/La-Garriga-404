# Datos y referencias
Cartografía: © OpenStreetMap contributors — https://www.openstreetmap.org/copyright
Datos obtenidos de la API OSM 0.6 el 18/12/2026: https://api.openstreetmap.org/api/0.6/map
Base de datos y extracto derivado publicados con ODbL 1.0: https://opendatacommons.org/licenses/odbl/1-0/
La representación gráfica de juego se simplifica a partir de vías, huellas, caminos, polígonos y POI; no se incluyen tiles gráficos de OSM. Las alturas sin atributo, vegetación complementaria, texturas, estilos de fachadas y modelos de vehículos originales son recreaciones.

La geometría/etiquetas de las teselas consultadas se incluyen en data/OSM-LaGarriga-2026-12-18.zip (eliminados atributos de identidad del colaborador y changeset). Los datos derivados procesables están en src/map-data.mjs, los hashes y límites originales en OSM-SOURCE.json y el transformador en tools/compile-osm.py. No se publican datos personales añadidos ni ubicación de la vivienda del usuario.

Contexto de patrimonio (fuentes públicas, no imágenes ni modelos copiados):
- Ajuntament de la Garriga, Illa Raspall: https://lagarriga.cat/la-garriga/equipaments/conjunt-modernista-illa-raspall
- Ajuntament de la Garriga, La Doma: https://www.lagarriga.cat/equipaments/la-doma
- Ajuntament de la Garriga, Can Raspall: https://lagarriga.cat/la-garriga/equipaments/can-raspall
- Patrimonio constructivo: https://www.diba.cat/es/web/spal/-/pla-de-proteccio-del-patrimoni-i-cataleg-de-bens-historics-i-ambientals-de-la-garriga
No se han copiado edificios como modelos exactos ni las interfaces/activos de otro videojuego. Interiores Club 404 y Garaje 404 son ficticios.

## Alpha 0.11
El atlas de materiales de Carrers (premium-godot/art/materials.png) fue generado mediante IA para el juego. No es fotografía de los edificios reales. Las texturas de Vespre y su procedencia se detallan en premium-godot/README.md.

## Alpha 0.13
El atlas de escaparates art/aparadors.jpg es una creación con IA para esta edición. Las tiendas son ficticias. Los materiales, ornamentos, plantaciones y luces de El Passeig son interpretaciones artísticas sobre la cartografía indicada anteriormente. No se ha hecho fotogrametría.

## RADIO-ENGINE-404

Audio original generado para este proyecto mediante Sound: 22 instrumentales y 2 locuciones de una voz ficticia bilingüe autorizada para este proyecto. La relación de archivos y sus títulos se registra en [RADIO-ENGINE-404.md](RADIO-ENGINE-404.md). No incluye obras musicales ni grabaciones protegidas de terceros obtenidas de fuentes externas. Los archivos personales no forman parte del repositorio ni se redistribuyen.

## Mediterranean Visuals · 0.93.0

`premium-godot/art/nature_materials.jpg`: atlas de cuatro materiales originales generado para este proyecto mediante ImageGen (tierra/vegetación, teja, piedra y lecho fluvial), convertido a JPEG de alta calidad y con mipmaps en la importación. No es una fotografía ni reconstrucción exacta de propiedades o edificios reales.

## Real World GEO · 0.99.2

© Institut Cartogràfic i Geològic de Catalunya (ICGC), modelo de elevaciones LiDAR 2021–2023 (5 m) y ortofoto territorial 2025 (25 cm en origen). Datos bajo [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); recorte, remuestreo, cuantización y representación derivados para el juego. No implica aval del ICGC.

- [Modelo de elevaciones original](https://datacloud.icgc.cat/datacloud/model-elevacions-terreny/tif_unzip/model-elevacions-terreny-lidar-catalunya-5m-2021-2023.tif).
- [Servicio oficial de ortofoto](https://geoserveis.icgc.cat/servei/catalunya/orto-territorial/wms), capa ortofoto_25cm_color_2025.
- [Procedencia, parámetros y límites](REAL-WORLD-404.md).

## Real World Urban · 0.99.3

© ICGC, CC BY 4.0, [MDT LiDAR 1 m](https://datacloud.icgc.cat/datacloud/model-elevacions-terreny/tif_unzip/model-elevacions-terreny-lidar-catalunya-1m-2021-2023.tif) y [MDTe LiDAR 1 m](https://datacloud.icgc.cat/datacloud/model-elevacions-terreny-edificis/tif_unzip/model-elevacions-terreny-edificis-lidar-catalunya-1m-2021-2023.tif) 2021–2023. Alturas estimadas a partir de la diferencia de ambos modelos y huellas OSM (ODbL), sin datos de residentes. Metodología y limitaciones en REAL-WORLD-404.md.

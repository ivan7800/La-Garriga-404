# Importación opcional (cartografía real)
La vista inicial es ficticia. Para explorar vías basadas en datos reales, descarga un JSON de OpenStreetMap desde un servicio Overpass (p. ej. Overpass Turbo: https://overpass-turbo.eu/).
Consulta propuesta para un sector alrededor del centro. Reduce el rectángulo si el servidor no responde. Ejecuta la consulta y exporta los datos brutos en formato JSON (no GeoJSON).

```
[out:json][timeout:90];
(
  way["highway"](41.674,2.273,41.696,2.300);
  way["building"](41.674,2.273,41.696,2.300);
  way["railway"="rail"](41.674,2.273,41.696,2.300);
  node["natural"="tree"](41.674,2.273,41.696,2.300);
  node["name"](41.674,2.273,41.696,2.300);
);
out geom;
```

En el juego: Menú → Importar JSON Overpass (OSM) → elegir el fichero. Se procesa localmente; no se suben archivos. Se comprueba que haya al menos 5 tramos de vía compatibles en un radio rectangular de 1,5 km del centro y se busca un origen libre. No se prueba la conectividad total de rutas. Si falla, se conserva el mapa anterior. Límite 28 MB, 160.000 elementos, 16.000 segmentos de vías y 6.000 edificios, aunque la calidad/velocidad en sectores grandes no ha sido medida. Las etiquetas de nombres aparecen como destinos cercanos a las vías.

Limitaciones: proyección local aproximada, edificios representados por cajas (sin mallas catastrales), no se incluye geometría del terreno, agua real ni OSM relations. El tráfico demo se desactiva en el mapa importado. Las rutas pueden incluir vías desconectadas, y su línea de minimapa indica el destino, no un GPS giro a giro. No se conserva el JSON en localStorage. La consulta no ha sido ejecutada en el entorno de desarrollo; el conversor tiene casos de prueba sintéticos. No se debe presentar la preview como una réplica fiel de La Garriga.

Datos importados: © OpenStreetMap contributors, ODbL 1.0; https://www.openstreetmap.org/copyright. Respeta las obligaciones de atribución/licencia si distribuyes datos OSM derivados.

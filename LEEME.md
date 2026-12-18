# LA GARRIGA VICE — 404
## RC4.0 · Urban Life (Controls Preview)
18/12/2026 – actualización de desarrollo, no versión GOLD.

**Abrir:** descomprime el ZIP en una carpeta nueva. Abre LA-GARRIGA-VICE-404.html en Chrome, Edge o Firefox con WebGL. También puedes usar ABRIR.bat (Windows) o `bash abrir.sh` (Linux). El archivo incluye la cartografía OSM real, los modelos y el código, no necesita npm ni Internet. El paquete previo RC2 se conserva en legacy sin cambios. No necesitas permisos de administrador.

### Correcciones RC4.0
- A / flecha izquierda y D / flecha derecha giran en la dirección correspondiente vista desde el jugador, en las tres cámaras y a pie. En marcha atrás se conserva el giro físico inverso de la carrocería.
- Teclado, flechas y táctil mantienen sus pulsaciones independientes. Ambos Shift permiten correr. Liberar un control no cancela otro todavía pulsado.
- Stick izquierdo y cruceta izquierda/derecha del mando dirigen el vehículo/personaje. Start abre o cierra ajustes. El clima sigue en T/Y y en ajustes. El soporte de mando físico sigue pendiente de prueba.
- El guardado de RC3 se conserva sin cambiar la clave. Consulta QA-RC4.0.md.

### Contenido heredado de RC3
- 10 respuestas OSM API 0.6 (9 teselas más una central solapada; deduplicadas) adquiridas el 18/12/2026. 180 vías con nombre, 3.596 segmentos transitables, 2.100 tramos de caminos/peatonales, 1.515 huellas de edificio, 195 polígonos de usos del suelo, 362 puntos/lugares (incluidas vías), 96 árboles mapeados; coordenadas locales en un rectángulo de unos 2,2 × 2,45 km. No equivale al límite municipal, ni garantiza cobertura completa de cada infraestructura.
- Punto de partida en El Passeig. GPS sobre grafo dirigido, búsqueda de calles/lugares; las rutas respetan los sentidos de vía OSM modelados. Misión/destino se ajusta a un nodo accesible próximo, no a la puerta real.
- Huellas poligonales, tejados estilizados, materiales, balcones/ventanas, farolas, árboles de decoración y culling por áreas. Sin relieve ICGC, texturas fotográficas ni modelos arquitectónicos medidos.
- Torre Iris, Casa Barbey, Can Raspall, Ayuntamiento, Plaça del Silenci, Sant Esteve, la Doma, Alhambra, Balneario Blancafort y refugio de la estación como referencias reales. Geometría basada en OSM; ornamento, alturas sin dato y acabado estimados. Algunas ubicaciones etiquetadas son POI; no todos poseen una huella propia.
- Seis coches originales con mejoras geométricas, llantas negras/plata, diez colores y cuatro tapicerías. Cabina 3D con volante, salpicadero, display, espejos y vista desde el puesto de conducción. Instrumentación del HUD funcional; los displays de la malla son decorativos.
- Tráfico siguiendo segmentos conectados, peatones con variaciones, respuesta de proximidad, cinco niveles de búsqueda policial, hasta tres unidades, sanción y pérdida de búsqueda. IA simplificada; no hay simulación de semáforos ni daños físicos.
- Seis encargos: Entrega de medianoche, Cliente de prestigio, Huellas del modernismo, Gran ruta 404, Operación Eclipse, Ecos del silencio. Recompensas, estados fallo/éxito, cronómetro cuando procede, navegación. Sin narrativa extensa, diálogos/actores ni violencia explícita.
- Garaje privado y Club 404, dos interiores ficticios explorables (accesibles desde menú I, no recreaciones de locales reales; transición de sesión, no puerta física). Se conserva posición y estado del exterior al volver.

### Controles
| Tecla / botón | Acción |
|---|---|
| A / ← y D / → | Izquierda y derecha |
| W / ↑ y S / ↓ | Avanzar y frenar/retroceder |
| Espacio | Freno |
| E | Entrar/salir del coche, detenido y cerca; salir de un interior |
| C | Deportiva, elevada, cabina/primera persona |
| Shift | Correr a pie |
| G | Garaje; personalización |
| J | Agencia de misiones (iniciar o cancelar) |
| F | Mapa, buscar destino y GPS |
| I | Interiores ficticios y regreso |
| T / Y | Día/noche; clima |
| M | Silenciar/activar audio sintético |
| Esc | Ajustes, mapa demo RC2, mapa real, recuperación o capturar imagen |

Mando estándar experimental (RT/LT acelerador/reversa, stick izquierdo o cruceta izquierda/derecha para dirección, A frena, X entra/sale, RB cambia cámara, Y garaje, Back misiones, cruceta arriba mapa, Start abre/cierra menú). Controles táctiles visibles cuando el navegador detecta puntero grueso. Pendiente comprobar hardware. La física sigue siendo arcade. La velocidad límite mostrada en la interfaz es un valor de juego según categoría de vía, no legislación real.

Seleccionar coche recupera el punto de aparición y cancela el encargo activo (no se permite durante búsqueda). Entrar a un interior exige estar detenido y fuera de búsqueda. El guardado local migra progreso de RC2 si disponible en el mismo origen; el nuevo guardado emplea otra clave. Si localStorage está deshabilitado, funciona sin guardar. Las misiones en curso y la posición se reinician al recargar.

## Construcción y QA
Node 22+ para reconstruir, no para jugar:
```sh
node build.mjs
node --test tests/*.test.mjs
```
El compilador de datos usa Python 3 (stdlib), `python tools/compile-osm.py <directorio-de-teselas-OSM>`. Los XML se conservan en data/OSM-LaGarriga-2026-12-18.zip. Ver OSM-SOURCE.json y ATTRIBUTION.md.
Render de evidencias nativo Linux:
```sh
node tools/export-native.mjs
python tools/render-native.py
```
Necesita Python numpy/Pillow/EGL/GLES. Ver QA-RC3.md. Los JPG son renderizaciones del motor, no capturas de navegador.

**Limitaciones importantes:** no se ha podido ejecutar una partida en Chromium real en el entorno de creación: falta el binario y la descarga de Playwright devuelve HTTP 403. Los tests de integración son DOM/WebGL simulado, y el render nativo está verificado aparte. No hay FPS certificados, prueba física Windows 11/Linux/iPhone/mando, reproducción exacta de edificios/cabinas ni calidad fotorrealista. La publicación se gestiona desde el repositorio GitHub ivan7800/La-Garriga-404. Consulta Actions para el estado del último despliegue.

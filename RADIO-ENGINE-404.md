# RADIO-ENGINE-404 · Catálogo ampliado 0.97.1

Radio original para La Garriga Vice 404. Las grabaciones instrumentales y la voz ficticia bilingüe fueron generadas específicamente para este proyecto mediante Sound. No se han descargado canciones de terceros ni se usan emisoras comerciales, streaming, publicidad ni DRM.

| MHz | Emisora | Estilo / pista original | Carpeta |
|---|---|---|---|
| 90.2 | Rock Congost | Rock · Asfalt Calent | rock |
| 103.6 | Dark Signal / Fosca | Dark ambient · Freqüència de Boira | dark |
| 104.8 | Country Road / Carretera 17 | Country · Camí dels Pins | country |
| 97.3 | Electric Night / Vapor | Electrónica · Línia Verda | electric |
| 95.8 | Urban 404 / Batec | Hip hop instrumental · Pas del Pont | urban |
| 99.1 | Mediterrània / La Doma | Mediterránea · Sol a la Doma | med |
| 88.4 | Retro 404 | Synthwave · Passeig de Nit | retro |
| 91.7 | Vallès FM | Indie · Carrers de Llum | indie |
| 93.5 | Midnight Jazz | Jazz · Cafè del Congost | jazz |
| 101.4 | Classic Gold | Neoclásica original · Clariana | classic |
| 106.2 | Chill 404 | Lo-fi · Llums de Pluja | chill |
| 107.7 | Ràdio La Garriga 404 | Locución y música: dos boletines ficticios bilingües y Sol a la Doma | local |

Las once primeras piezas duran 75 s cada una. El catálogo ampliado suma once piezas de 90 s, para un total de 22 composiciones originales. Los boletines duran 23 y 28 s. La voz no identifica ni imita a una persona real. Los textos se refieren al pueblo virtual; el reloj y clima mostrados por la emisora son los de la simulación. No se pretende emitir noticias reales.

Los OGG Vorbis se distribuyen como parte del juego. Las fuentes y referencias privadas de generación no se incluyen en el repositorio. La disponibilidad sin DRM no implica derechos sobre archivos añadidos por el usuario: utiliza música propia o autorizada.

## Segunda tanda original

| Emisora | Título | Archivo |
|---|---|---|
| Rock Congost | Kilòmetre Zero | rock-02.ogg |
| Dark Signal | Ombra del Congost | dark-02.ogg |
| Country Road | La carretera de les vinyes | country-02.ogg |
| Electric Night | Circular Nord | electric-02.ogg |
| Urban 404 | Entre blocs | urban-02.ogg |
| Mediterrània | Finestra al Vallès | med-02.ogg |
| Retro 404 | Neó a la C-17 | retro-02.ogg |
| Vallès FM | Diumenge a l'estació | indie-02.ogg |
| Midnight Jazz | Última taula | jazz-02.ogg |
| Classic Gold | Bosc de llum | classic-02.ogg |
| Chill 404 | Sota els til·lers | chill-02.ogg |

Contenido único: 31 min 6 s. Ràdio La Garriga incorpora las dos piezas mediterráneas y los boletines. Los nuevos archivos se han decodificado y normalizado con FFmpeg (OGG Vorbis, 44,1 kHz, estéreo). La escucha humana integral está pendiente.

## Uso

- Teléfono (J) → Mercado, banco y radio → Emisoras FM. También Opciones → Ràdio 404.
- Selecciona la emisora, ajusta el volumen o apágala. El volumen de música es independiente del motor/sirena y la lluvia.
- Reproduce en coche, en ciertas tiendas y casas, con atenuación por distancia al vehículo aparcado y en el modo de misterio.
- La biblioteca personal en Windows/Linux se abre desde la radio. Copia tus OGG en la carpeta de la emisora deseada y pulsa Actualizar biblioteca. No se envían archivos a Internet. La edición web usa solo el catálogo integrado.
- Los índices 0–5 de las seis emisoras previas se conservan. Se amplían a 0–11 sin cambiar el formato de la partida. El orden recorre todas las pistas válidas de una emisora antes de repetir, y evita repetir la última al comenzar el próximo ciclo. Las pistas se cargan al sintonizar, con dos reproductores y fundido de 0,55 s.

## QA y límites

`qa_radio.gd` comprueba cada catálogo, biblioteca local, cambio de pista, mute y fundido; `qa_radio_game.gd` comprueba UI, guardado, restauración y audio contextual. En Actions se ejecutan las pruebas junto con el resto del juego y el smoke web.

La biblioteca fundacional no alcanza aún el objetivo de catálogo GOLD (220 composiciones, programación, cuñas y más boletines). La sintonía local usa boletines pregrabados, no locución dinámica del tiempo o eventos. El audio se midió técnicamente; quedan pendientes la escucha humana, calidad de pronunciación, mezcla en altavoces reales y cobertura de dispositivos.

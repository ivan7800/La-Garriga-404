# La llave del puente · Casa del Pont

Abre el teléfono con J o TEL y selecciona Mapa y GPS → La llave del puente. Marca el destino en exploración libre. Si hay una misión en curso, termina el tramo antes de cambiar de modo.

Entra a pie con H o LOCAL. Abre otra vez el teléfono y selecciona La llave del puente. La carta y las conversaciones se leen en pantalla. Para marcar el siguiente destino, sal del local y vuelve al mapa. La visita normal al alojamiento y sus tarifas siguen disponibles.

Al resolver el acertijo, el perfil recibe 350 CR una sola vez. En Casa del Pont abre el expediente para entrar en tu habitación. Allí E, Y o ACCIÓN abre las opciones de descanso y vestuario. H o SALIR devuelve al jugador a la calle. El descanso recupera salud y energía y adelanta el reloj seis horas.

## Prueba automatizada con Godot 4.8 en Linux

Desde premium-godot tras importar los recursos, ejecuta

    XDG_DATA_HOME=$(mktemp -d) godot --headless --script "$PWD/../qa/020/pont.gd"

La prueba coloca al personaje en cada entrada, usa los botones del teléfono, comprueba los destinos GPS, el acertijo y la recuperación del estado guardado. También fuerza el rechazo de una partida inválida y verifica que el cobro se revierte. No evalúa visualmente el mobiliario ni conduce por las calles entre locales.

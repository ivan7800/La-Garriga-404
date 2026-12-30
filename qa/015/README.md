# Radio 404 · El Passeig

En exploración libre, ve a pie a la farola marcada RÀDIO 404 01 junto al inicio de El Passeig (x 4,08, z 0). Usa la acción de interacción o Y. Sigue las placas 02 y 03 hacia z 118 y 244. Si hay una marca manual del mapa, bórrala para ver el objetivo. La persecución impide interactuar. Cada paso guarda el progreso y el último paga 250 CR una sola vez por perfil. Los diálogos se leen en pantalla.

Prueba desde premium-godot tras importar el proyecto con Godot 4.8 en Linux.

    XDG_DATA_HOME=$(mktemp -d) godot --headless --script "$PWD/../qa/015/radio.gd"

La prueba mueve al personaje a las tres placas. Quedan por revisar a mano el trayecto, la iluminación nocturna, la mezcla de audio y los mandos.

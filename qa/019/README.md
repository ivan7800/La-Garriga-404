# Interfaz de campaña

Inicio y pausa muestran el objetivo si el perfil ya ha empezado. El teléfono incluye un botón para volver a la partida. En Opciones se indica la resolución de renderizado relativa a la ventana. Los indicadores y controles del modo independiente OVERDRIVE se conservan.

El mapa de campaña mantiene el norte arriba y muestra 380 metros por lado al conducir. El punto dorado marca el destino o su dirección en el borde. El GPS calcula la distancia por los segmentos de la ruta disponible. Indica el primer giro superior a 0,62 radianes en los próximos 160 metros. Sin ruta indica la distancia directa y no propone un giro. La señal de marcha D, N o R depende de la velocidad longitudinal.

En táctil, prueba la entrada y salida del coche, la frenada, la visita a un local, una pelea y el uso de un botiquín. El teclado y el mando mantienen sus asignaciones. Los controles de combate aparecen con un rival visible y los servicios del coche requieren aparcar.

## Pruebas desde premium-godot en Linux

    godot --headless --import
    XDG_DATA_HOME=$(mktemp -d) godot --headless --script "$PWD/../qa/019/ui.gd"
    XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 -- --self-test

La prueba verifica los rectángulos de botones en el lienzo de 1280 × 720, los dos idiomas, los giros, la proyección del mapa y la visibilidad de los controles. Quedan por validar el contraste sobre el juego renderizado, la legibilidad en pantallas pequeñas y el tacto en dispositivos físicos.

# Ciudad viva · El Passeig

Para ver una terraza, abre El Passeig desde el menú y selecciona Mediodía y Otra vista una vez. La segunda cámara mira al café situado cerca de X −9, Z −15. Al elegir Noche, las mesas se recogen y el letrero indica el cierre.

En exploración libre, las tres terrazas próximas al inicio de El Passeig tienen mesas decorativas sin colisión. Los carteles cambian a las 8, 13, 16, 19 y 22 h. Los sonidos de vajilla usan el volumen ambiental de lluvia, se atenúan en coche y dejan de sonar a 16 metros. Con tiempo seco y fuera de hora punta, los peatones que pasan cerca pueden detenerse una vez por trayecto. Una persecución cercana interrumpe la pausa.

Con lluvia plena, los vehículos ambientales reducen la velocidad objetivo un 16 % y aumentan la distancia de seguimiento en 1,25 m. Se conserva la conducción del jugador.

## Reproducción desde premium-godot en Linux

    godot --headless --import
    XDG_DATA_HOME=$(mktemp -d) godot --headless --script "$PWD/../qa/017/street.gd"
    XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 -- --self-test

La prueba comprueba distancias a los ejes de paso y postes, horarios, idioma, audio, seguimiento y reacción de un peatón colocado cerca de una terraza. Falta valorar en movimiento el encuadre, el volumen y el tráfico de los 80 encargos.

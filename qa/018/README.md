# Conducción en El Passeig

En campaña, prueba el azul y el rojo desde la cámara exterior. Compara el giro del rojo y el del azul a igual velocidad. Frena con Espacio, usa S para retroceder y prueba la frenada en curva con lluvia. Los dos resaltes de 6 cm están en Z −22 y 16. La suspensión mueve las ruedas y la carrocería sobre un plano de colisión. Los coches con carrocería Coachwork usan el material Ruby para iluminar los pilotos traseros. Las marcas de rueda reutilizan 160 segmentos. En OVERDRIVE, R limpia las marcas y Tab cambia de modo.

Las patrullas de apoyo conservan brevemente el último punto de interceptación estimado cuando pierden contacto visual. La cámara de seguimiento de campaña anticipa el desplazamiento en las vistas exteriores 0 y 1 con el ajuste de reducción de destellos desactivado.

## Pruebas desde premium-godot en Linux

    godot --headless --import
    XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 -- --self-test
    XDG_DATA_HOME=$(mktemp -d) godot --headless --script "$PWD/../qa/018/road.gd"
    XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script res://overdrive/drive_test.gd
    XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 res://overdrive/pilot.tscn -- --pilot-test

Pendientes de revisión física en pantalla la visibilidad de las luces, la comodidad de cámara y los cruces de tráfico de los 80 encargos.

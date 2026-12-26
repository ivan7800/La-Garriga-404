# Encargos y asistencia · Godot 4.8 estable

Desde la raíz, tras importar el proyecto y generar los sectores, con `GODOT` apuntando al ejecutable 4.8.

```bash
export GODOT=/workspace/.lg404/Godot_v4.8-stable_linux.x86_64
qa/routes-404.sh 14 17
qa/routes-404.sh 1 17
qa/routes-404.sh
(cd premium-godot && XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --fixed-fps 20 --script ../qa/routes/assistance.gd)
```

El tercer comando solicita los 80 consecutivos. Cada invocación usa un perfil temporal vacío. El script comprueba código de salida, inicio, secuencia sin saltos ni duplicados, resultado final y ausencia de errores en el registro. Si el primer encargo es superior a uno, `FIXTURE` advierte que se ha adelantado el contador para diagnóstico. A partir del encargo 1 se usa el valor natural del perfil sin escribir el contador. El piloto aplica entradas de movimiento y freno. Para hablar, pedir coche, combatir o comprar llama a las acciones existentes del juego. Solo se miden segundos simulados a 20 Hz. Quedan pendientes aceptación manual a 60 Hz y pruebas físicas de mando y teclado.

## Comparación 14–17 con inicio preparado

Base `663dafa`, Linux, Godot 4.8.0 estable oficial 6b1d9928d, sin pantalla, sectores precalculados, perfil 1. Para reproducir la base desde su carpeta premium-godot usar `XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --fixed-fps 20 --script res://journey.gd -- --contracts 14 17`. El piloto anterior no etiquetaba el adelanto del contador a 13. Ver los dos registros `14-17-*.log`.

| Encargo | Avisos antes → después | Diagnóstico |
|---|---|---|
| 14 | 0 → 0 | Terminó a los 60,6 s en ambas pasadas. |
| 15 | 7 → 2 | En (-178,-309) dos contactos estáticos y en (-241,-289) tres. Ahora una maniobra en cada punto. Los dos contactos móviles junto a (-181,200) no se repitieron con el nuevo horario de paso. |
| 16 | 2 → 1 | En el entorno de (-113,-131) la ruta gira desde (-110,-131) hacia (-108,-129). Dos salidas contra un cuerpo estático junto a (-108,-128). Ahora basta una marcha atrás en (-109,-128). |
| 17 | 8 → 2 | En el giro inicial había tres avisos sin contacto lateral identificado y tres estáticos. Queda uno estático. En (-70,104) había un estático y un móvil. Queda el estático. La cuenta atrás de 240 s alcanzó para completar el tramo en ambas pasadas. |

En total, 687,7 → 516,3 s simulados y 17 → 5 avisos de inmovilidad. Un aviso se activa tras 1,8 s sin desplazarse más de un metro. `none` significa que no se identificó un contacto lateral en ese paso. Las cifras no cuentan todas las colisiones ni prueban que haya desaparecido un defecto del mapa.

En la primera tentativa el piloto mantenía el giro de avance al retroceder y repetía el choque. Ahora contravolantea primero y alterna al repetir en el mismo entorno. Cinco intentos dispersos ya no disparan el abandono del vehículo. Al apearse para pedir asistencia camina al contacto en vez de volver a montar de inmediato. Con menos de 20 unidades de combustible o desgaste de motor de al menos 80 solicita el préstamo desde las proximidades del contacto antes de empezar. En esta pasada lo pidió en los encargos 14 y 15. El juego conserva sus reglas, temporizadores, daños y colisiones. Los avisos restantes requieren revisión de geometría y maniobra con una persona antes de cerrar G1.

## Asistencia con combustible agotado y daños máximos

Prueba unitaria con posiciones y estados preparados en los 15 capítulos y 48 encargos de conducción. Comprueba rechazo a 9 m y entrega a 6 m, aparcamiento válido, combustible restaurado, carrocería y cuatro componentes reparados sin avanzar la misión. La entrega puede esperar hasta 20 segundos simulados si hay tráfico. La primera prueba sin espera dio cuatro rechazos en (105,44, -159,14) con la misma instantánea de tráfico. Una consulta de física detectó un vehículo móvil en la calzada. Al dejar circular el tráfico la entrega se desbloqueó. Los 63 casos superaron la comprobación con reintentos, incluido el capítulo 3 tras tres segundos simulados. Ver `assistance.log`.

## Inicio limpio y fallo histórico del 17

En la base ejecutamos `XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --fixed-fps 20 --script res://journey.gd -- --contracts` sin rango. Completó del 1 al 16. El tramo cronometrado del 17 comenzó en 4.350,6 s y volvió a la fase de recogida en 4.590,5 s al vencer el plazo. Detuvimos esa pasada tras reproducir el fallo del primer intento. No prueba un bloqueo permanente. Ver `1-80-before-interrupted.log`.

Los dos registros del perfil de prueba indicaban depósito vacío, carrocería al 100 % de daño y motor al 100 % de desgaste. En estas condiciones la velocidad objetivo máxima de avance del coche base queda en 2,8 m/s, según `drive` de `main.gd`. En 240 s apenas se pueden cubrir 672 m ideales sin giros, frenadas ni choques. La distancia en línea recta desde el punto de partida real al objetivo es de unos 643 m y la ruta por calles obliga a desviarse. Se conserva el límite de tiempo. Para reproducir los extractos `save-*.log` desde el perfil temporal de cada prueba, entrar en LaGarrigaVice404-Premium y ejecutar lo siguiente.

```bash
grep -E '^(fuel|errands|blue|red|garage|[0-9]:|".*parts)' progress-life-*.cfg
```

Con el piloto corregido, `qa/routes-404.sh 1 17` verificó las 17 entregas consecutivas desde cero en 3.606,1 s simulados, con 18 avisos y código 0. Se pidieron préstamos desde los contactos 9, 13, 15 y 16. El tramo cronometrado del 17 terminó al primer intento en unos 95,7 s de los 240 disponibles. El último guardado conserva 17 entregas, 38,65 unidades de combustible y 42 de desgaste de motor. Ver `1-17-after.log` y `save-after.log`. El piloto utilizado corresponde al SHA-256 `7daaf5db8568116e51539e4bcba72b750eba8af085c73d6cf553c70085494c77` de `premium-godot/journey.gd`. La prueba se inició antes de integrar los cambios independientes de rendimiento de ciudad.

Los seis avisos a pie se repartieron entre los encargos 1, 3, 7 y 8. En coche se registraron doce. El 13 acumuló tres junto a la misma curva, el 14 tuvo uno al llegar desde el 13 y el 16 registró un vehículo móvil además del giro ya localizado. El registro identifica cada coordenada, objetivo y tipo de contacto. Queda pendiente ejecutar los 80 consecutivos, revisar maniobras con intervención humana y ensayar los cruces en ambas direcciones con tráfico variable.

Como prueba negativa del verificador, se alteraron copias locales del registro de 14–17. Rechazó una entrega ausente, una duplicada, una declaración de inicio preparado ausente y un registro truncado. También propagó el código 7 de una ejecución interrumpida de prueba.

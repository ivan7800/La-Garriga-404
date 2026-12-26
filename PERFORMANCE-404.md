# Perfilado de Alpha · Omega

Para la Alpha 0.14 se midió el coste de actualizar la población en CPU. Ver [método y límites](qa/014/README.md). Las mediciones gráficas siguientes son históricas.

## Fachadas
La línea base vuelve a descomprimir y crear mallas al desandar el camino. La caché FIFO de 7bf9ad9 solo retiene seis mallas ligeras retiradas y las extrae al reactivarlas. No retiene nodos ni toca colisiones. En qa_stream.gd, 150 posiciones de ida y vuelta por vuelta, una de calentamiento y tres medidas, las sumas de sectores visibles coinciden (578). La mediana del p99 de refresh_detail bajó de 14,718 a 0,152 ms. El p95 bajó de 0,662 a 0,072 ms. La mediana de la llamada típica subió de 38 a 40 µs y la memoria estática final subió 1.553.464 bytes. Se conserva por los picos en recorridos de retorno. No acelera la primera carga. Registros en qa/omega/stream-*.log. La máquina compartía CPU con QA.

## Renderizado
Prueba sintética con cámaras programadas, cinco tramos de seis segundos, una ejecución de calentamiento descartada y tres medidas en cada lote. Datos de qa/omega/bench, tabla regenerable con python3 qa/omega/report.py. Perfil ligero, ventana X11 notificada por Godot de 1180×812, imagen útil capturada a 1180×663, escala solicitada 0,60. Medianas por tramo, rango de medias FPS entre pasadas. El medidor original carecía de p95.

| Tramo | FPS antes (rango) | FPS después (rango) | 1% low después | p95 ms después | p99 ms antes → después |
|---|---|---|---|---|---|
| passeig | 3.96 (3.65–6.15) | 5.40 (5.15–5.71) | 0.65 | 309.54 | 1663.39 → 1546.39 |
| traffic | 10.80 (7.60–11.11) | 10.10 (5.09–11.26) | 2.96 | 189.38 | 150.15 → 337.30 |
| rain | 7.53 (6.81–10.42) | 10.81 (6.87–12.09) | 4.68 | 147.94 | 227.80 → 213.60 |
| pursuit | 6.45 (5.55–8.76) | 7.96 (6.16–11.00) | 4.37 | 198.65 | 357.46 → 229.04 |
| night | 7.88 (5.10–11.13) | 8.13 (7.07–8.72) | 3.92 | 219.02 | 232.06 → 255.11 |

Estos resultados corresponden a llvmpipe con carga concurrente variable. El benchmark recorre otra ruta que el microbenchmark. Los intervalos se solapan y hay pocas muestras por tramo, a menudo una sola en la cola del 1 %. No se atribuye la variación de FPS a la caché. Los máximos de primitivas incluyen tipos distintos de triángulos. La memoria de vídeo notificada por Mesa no acredita VRAM física. El intento Forward+ volvió a Compatibility por falta de VK_KHR_surface (qa/omega/vulkan.log). No hay comparativa Vulkan válida.

Los perfiles Ultra Low, Intel UHD, Low, Medium, High, Ultra, Steam Deck y Web combinan cuatro niveles internos con escala y alcance distintos. Se mantienen los campos antiguos y la selección por perfil. La resolución dinámica opcional cambia en pasos de 0,05, con tres segundos por debajo de 27 FPS, diez por encima de 36 y cuatro de espera tras cada cambio. No actúa en el benchmark. Validación de umbrales en qa_campaign.gd, calibración real pendiente.

## Piloto con imagen

Medición continua de la escena de carrera y huida en el código de ce49ec7, antes de filtrar los impactos con cuerpos estáticos. Editor 4.8, Mesa llvmpipe con dos hilos de rasterización, audio Dummy, resolución pedida 1280 × 720, viewport real notificado 1180 × 812 y escala fija de 0,60. Se desconoce la resolución interna exacta del búfer. Carga compartida con recorridos de QA, exportación y después Chromium. El guion descarta 30 s y observa cada final de dibujo durante 600,09 s, incluyendo la transición de las pruebas de derrota a las vueltas. Se completaron 27 vueltas durante la ejecución total. El muestreo se detuvo por duración, sin llegar al final del estrés. [Registro original](qa/omega/render.log).

| Fotogramas | FPS medios | FPS equivalentes a la mediana de intervalo | 1 % bajo | Mediana | p95 | p99 | Intervalos de más de 100 ms |
|---|---|---|---|---|---|---|---|
| 5046 | 8,41 | 9,73 | 2,37 | 102,76 ms | 224,79 ms | 343,10 ms | 2760 |

La carga gráfica por software resulta insuficiente para juego fluido en este equipo. Máximos de 202 llamadas, 286 931 primitivas y 161 953 825 bytes de memoria estática. Se usa el mayor valor observado en cada escena como referencia para investigar aumentos en condiciones equivalentes. El contador de primitivas no permite presupuestar triángulos exactos. La GPU física y la CPU no se pueden aislar en llvmpipe. La pérdida de rendimiento durante la carga concurrente impide atribuirla a un objeto concreto.

## Sesiones sin imagen

En ce49ec7 se midieron 1850,97 s de reloj con el ejecutable Linux, 94 vueltas en 1815 s simulados, p50/p95/p99 del intervalo entre pasos de física de 16,663/19,052/31,902 ms. Los 898 nodos al final de las vueltas se mantuvieron estables. El RSS tras 10 s fue 284 344 KiB y al final 283 680 KiB con un pico muestreado de 284 364 KiB tras el arranque. El arranque del juego registró 4721 ms y el de la escena 1861 ms. Estos datos no descartan fugas pequeñas. El ejecutable corregido 187f9c0 se volvió a probar [en modo acelerado](qa/omega/candidate-stress.log) durante otras 94 vueltas y 1815 s simulados. Falta repetir con reloj real y hardware objetivo sobre el candidato final.

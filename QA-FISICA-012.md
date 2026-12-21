# La Garriga Vice 404 · Aceptación de la Alpha 0.12

Estado abierto. Utilizar una copia del perfil y el mismo paquete para todas las pruebas de cada sistema. Registrar commit, SHA-256 del paquete, fecha, plataforma, CPU, GPU, controlador, RAM, pantalla, dispositivo de entrada y salida de audio. Los objetivos de rendimiento son propuestas internas. Ningún informe automático sustituye la observación de jugadores.

## Rendimiento

1. Descomprimir el ZIP de Windows o Linux y ejecutar `Medir-GPU.cmd` o `sh medir-gpu.sh`. Mantener la ventana activa durante las cinco escenas. La predeterminada usa 1280 × 720 y escala 3D del 83 %. Conservar JSON y CSV originales.
2. En Windows buscar en `%APPDATA%\LaGarrigaVice404-Premium`. En Linux buscar en `${XDG_DATA_HOME:-$HOME/.local/share}/LaGarrigaVice404-Premium`. Comprobar el nombre del adaptador con el sistema y confirmar que se está usando la GPU prevista.
3. Ejecutar `python qa/benchmark-012.py informe.json` tres veces, una por informe. Registrar todas las pasadas en frío y en caliente. La propuesta inicial exige 30 FPS de media y p99 de 50 ms como máximo por escena y pasada. El código 1 marca informe inválido, 2 software o entorno sin pantalla, 3 rendimiento insuficiente y 0 métricas dentro del objetivo con hardware aún por verificar.
4. Recorrer El Passeig, tráfico, lluvia, persecución y noche manualmente. Registrar tirones al entrar en otra zona, memoria inicial y final, hora y ubicación. Repetir después de 60 minutos. Probar también en el navegador de destino y en el dispositivo portátil antes de anunciar soporte.

## Sesión observada

| Prueba | Condición de aceptación | Estado |
|---|---|---|
| Inicio sin ayuda | El jugador comienza, descubre el objetivo y llega al primer contacto sin instrucciones externas | Pendiente |
| Mando | Navegar desde inicio, conducir, frenar, abrir teléfono, pausar, desconectar y reconectar sin entrada retenida | Pendiente |
| Cámara y colisión | Repetir capítulos 4 y 36 y encargos 61 y 69. Comprobar salida de callejón, giros, marcha atrás, cámara junto a pared y desembarco | Pendiente |
| Accesibilidad | Cambiar teclas en ambos idiomas, probar conflicto, cancelar, restaurar, invertir Y, contraste, lluvia sin destello y cambio de perfil | Pendiente |
| Sonido | Escuchar con auriculares y altavoces. Verificar niveles por separado, mute, pausa, regreso al juego y ausencia de saturación, cortes o bucles superpuestos | Pendiente |
| Campaña | Completar el prólogo y los 45 capítulos sin asistencia. Registrar elecciones, tiempo real y dificultades. Verificar los cinco desenlaces en partidas separadas | Pendiente |
| Encargos | Completar los 80 consecutivos desde el primer encargo sin cambiar el contador. Comprobar pagos, vehículos, daños, combustible, temporizadores y recuperación al cargar | Pendiente |
| UX y estabilidad | Registrar intentos, abandonos y recuperación tras cierre. Ningún bloqueo de progreso, pérdida de perfil ni cierre inesperado | Pendiente |

Para cada incidencia conservar versión, pasos, resultado esperado y observado, frecuencia, captura o vídeo y copia de prueba anonimizada. Repetir en el mismo equipo tras corregir. No trasladar aprobaciones entre versiones sin revisar el cambio.

## Distribución y tienda

- Mantener la etiqueta Alpha y separar la edición clásica de Godot. Validar instalación limpia, actualización desde 0.11, desinstalación y restauración en Windows y Linux con usuarios sin privilegios.
- Revisar la procedencia de datos OSM, créditos, texturas, fuentes, temas originales, modelos y material generado. Contrastar el inventario con ATTRIBUTION.md y los archivos empaquetados. Documentar la licencia de distribución del juego y guardar las autorizaciones.
- Definir tienda, territorios, precio, idiomas y dispositivos soportados. Revisar privacidad, clasificación de edad y condiciones de soporte con el responsable de publicación. Preparar capturas del juego, controles y requisitos medidos.
- Firmar el instalador con credenciales del titular cuando estén disponibles. Verificar hashes y preparar reversión al paquete anterior con copia de partidas. Revisar todos los bloqueos y aprobar expresamente la versión candidata antes de distribuirla como 1.0.

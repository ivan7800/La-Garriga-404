@echo off
setlocal
cd /d "%~dp0"
if not exist LaGarriga.pck goto missing
if not exist LaGarriga.exe goto missing
start "" /wait "%~dp0LaGarriga.exe" --rendering-method gl_compatibility --windowed --resolution 1280x720 -- --lite
if not errorlevel 1 exit /b 0
echo No se pudo iniciar el juego en modo ligero.
pause
exit /b 1
:missing
echo Extrae el ZIP completo en una carpeta antes de jugar.
pause
exit /b 1

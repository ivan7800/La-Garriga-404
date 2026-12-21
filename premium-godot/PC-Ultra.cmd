@echo off
setlocal
cd /d "%~dp0"
start "" /wait "%~dp0LaGarriga.exe" --rendering-method forward_plus -- --ultra
if errorlevel 1 (
 echo No se pudo ejecutar Forward+. Abre LaGarriga.exe en modo compatible.
 pause
 exit /b 1
)

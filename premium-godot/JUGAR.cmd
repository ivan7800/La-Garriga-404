@echo off
setlocal
cd /d "%~dp0"
if not exist LaGarriga.pck goto missing
if not exist LaGarriga.exe goto missing
start "" /wait "%~dp0LaGarriga.exe"
exit /b %errorlevel%
:missing
echo Extrae el ZIP completo en una carpeta antes de jugar.
pause
exit /b 1

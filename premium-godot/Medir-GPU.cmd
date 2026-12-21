@echo off
setlocal
cd /d "%~dp0"
echo Cinco tramos de 60 segundos. Deja el juego en primer plano.
start "" /wait "%~dp0LaGarriga.exe" -- --benchmark
if errorlevel 1 (
 echo No se completo la prueba.
 pause
 exit /b 1
)
echo Comprueba el adaptador y los cinco tramos del JSON mas reciente.
start "" explorer.exe "%APPDATA%\LaGarrigaVice404-Premium"
pause

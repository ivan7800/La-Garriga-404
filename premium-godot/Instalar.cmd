@echo off
setlocal
set "game=%LOCALAPPDATA%\LaGarrigaVice404\Alpha013"
if not exist "%~dp0LaGarriga.exe" goto bad
if not exist "%~dp0LaGarriga.pck" goto bad
if exist "%game%" (
 echo La carpeta de destino ya existe. Usa la copia instalada o mueve la carpeta antes de reinstalar.
 pause
 exit /b 1
)
mkdir "%game%" || goto bad
for %%F in (LaGarriga.exe LaGarriga.pck README.md ATTRIBUTION.md PC-Ultra.cmd JUGAR-LIGERO.cmd Medir-GPU.cmd) do copy /b "%~dp0%%F" "%game%\" >nul || goto bad
echo Instalado en "%game%". Para desinstalar borra esa carpeta. Tus partidas se conservan.
start "" "%game%\LaGarriga.exe"
exit /b 0
:bad
echo No se pudo instalar. Extrae el ZIP completo en una carpeta con permisos de escritura.
pause
exit /b 1

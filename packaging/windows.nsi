Unicode True
!include "MUI2.nsh"
Name "La Garriga Vice 404 · Alpha 0.93"
OutFile "LaGarriga-Setup-x64.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\LaGarrigaVice404\Alpha013"
SetCompressor /SOLID zlib
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Spanish"
Function .onInit
  IfFileExists "$INSTDIR\*.*" 0 ready
  MessageBox MB_OK "Ya existe una instalación. Desinstálala antes de continuar." /SD IDOK
  SetErrorLevel 2
  Abort
  ready:
FunctionEnd
Section
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  File "LaGarriga.exe"
  File "LaGarriga.pck"
  File "JUGAR.cmd"
  File "JUGAR-ULTRA.cmd"
  File "PC-Ultra.cmd"
  File "JUGAR-LIGERO.cmd"
  File "Medir-GPU.cmd"
  File "README.md"
  File "ATTRIBUTION.md"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  Delete "$SMPROGRAMS\La Garriga Vice 404 - Alpha 0.60.lnk"
  Delete "$SMPROGRAMS\La Garriga Vice 404 - Alpha 0.70.lnk"
  CreateShortcut "$SMPROGRAMS\La Garriga Vice 404 - Alpha 0.93.lnk" "$INSTDIR\LaGarriga.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha013" "DisplayName" "La Garriga Vice 404 - Alpha 0.93"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha013" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha013" "DisplayVersion" "0.93.0"
SectionEnd
Section "Uninstall"
  SetShellVarContext current
  Delete "$SMPROGRAMS\La Garriga Vice 404 - Alpha 0.93.lnk"
  Delete "$INSTDIR\LaGarriga.exe"
  Delete "$INSTDIR\LaGarriga.pck"
  Delete "$INSTDIR\JUGAR.cmd"
  Delete "$INSTDIR\JUGAR-ULTRA.cmd"
  Delete "$INSTDIR\PC-Ultra.cmd"
  Delete "$INSTDIR\JUGAR-LIGERO.cmd"
  Delete "$INSTDIR\Medir-GPU.cmd"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\ATTRIBUTION.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha013"
SectionEnd

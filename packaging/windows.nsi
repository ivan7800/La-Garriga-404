Unicode True
!include "MUI2.nsh"
Name "La Garriga Vice 404 · Alpha 0.11"
OutFile "LaGarriga-Setup-x64.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\LaGarrigaVice404\Alpha011"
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
  File "README.md"
  File "ATTRIBUTION.md"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\La Garriga Vice 404 - Alpha 0.11.lnk" "$INSTDIR\LaGarriga.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha011" "DisplayName" "La Garriga Vice 404 - Alpha 0.11"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha011" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha011" "DisplayVersion" "0.11"
SectionEnd
Section "Uninstall"
  SetShellVarContext current
  Delete "$SMPROGRAMS\La Garriga Vice 404 - Alpha 0.11.lnk"
  Delete "$INSTDIR\LaGarriga.exe"
  Delete "$INSTDIR\LaGarriga.pck"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\ATTRIBUTION.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\LaGarrigaVice404Alpha011"
SectionEnd

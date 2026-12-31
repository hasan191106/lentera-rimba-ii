Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"
!define PRODUCT "Lentera Rimba II"
!define VERSION "1.1.0"
!define APPKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\LenteraRimbaII"
!define SITE "https://github.com/hasan191106/lentera-rimba-ii"
Name "${PRODUCT}"
Caption "Instal ${PRODUCT}"
UninstallCaption "Hapus ${PRODUCT}"
OutFile "..\build\Lentera-Rimba-II-Setup.exe"
BrandingText "Jejak Tanpa Nama   /   v${VERSION}"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\${PRODUCT}"
InstallDirRegKey HKCU "${APPKEY}" "InstallLocation"
SetCompressor /SOLID lzma
SetCompressorDictSize 32
SetDatablockOptimize on
CRCCheck force
ManifestDPIAware true
VIProductVersion "1.1.0.0"
VIAddVersionKey /LANG=1057 "ProductName" "${PRODUCT}"
VIAddVersionKey /LANG=1057 "FileDescription" "Instal Lentera Rimba II - Jejak Tanpa Nama"
VIAddVersionKey /LANG=1057 "CompanyName" "hasan191106"
VIAddVersionKey /LANG=1057 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1057 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=1057 "LegalCopyright" "Lentera Rimba II | hasan191106"

!define MUI_ICON "Lentera.ico"
!define MUI_UNICON "Lentera.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "wizard.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "wizard.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "banner.bmp"
!define MUI_HEADERIMAGE_UNBITMAP "banner.bmp"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Lentera Rimba II$\r$\nJejak Tanpa Nama"
!define MUI_WELCOMEPAGE_TEXT "Jelajahi sembilan wilayah, hadapi para penjaga, dan temukan kembali ingatanmu dalam 40 episode.$\r$\n$\r$\nGame ini akan dipasang untuk akun Windows kamu. Siapkan sekitar 180 MB ruang kosong. Kamu bisa bermain tanpa koneksi internet.$\r$\n$\r$\nKlik Lanjut untuk memilih folder instalasi."
!insertmacro MUI_PAGE_WELCOME
!define MUI_PAGE_HEADER_TEXT "Lokasi pemasangan"
!define MUI_PAGE_HEADER_SUBTEXT "Pilih folder untuk Lentera Rimba II."
!define MUI_DIRECTORYPAGE_TEXT_TOP "Gunakan folder yang disarankan atau klik Cari untuk memilih folder kosong lain."
!define MUI_DIRECTORYPAGE_TEXT_DESTINATION "Folder game"
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE ValidateDirectory
!insertmacro MUI_PAGE_DIRECTORY
!define MUI_PAGE_HEADER_TEXT "Pintasan game"
!define MUI_PAGE_HEADER_SUBTEXT "Pilih cara membuka game setelah instalasi."
!define MUI_COMPONENTSPAGE_TEXT_TOP "Menu Start akan memuat pintasan game. Centang pilihan desktop jika ingin pintasan tambahan."
!define MUI_COMPONENTSPAGE_TEXT_COMPLIST "Komponen"
!define MUI_COMPONENTSPAGE_NODESC
!insertmacro MUI_PAGE_COMPONENTS
!define MUI_INSTFILESPAGE_FINISHHEADER_TEXT "Instalasi selesai"
!define MUI_INSTFILESPAGE_FINISHHEADER_SUBTEXT "Game telah dipasang di komputer ini."
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "Lentera Rimba II siap dimainkan"
!define MUI_FINISHPAGE_TEXT "Pilih Mulai bermain lalu klik Selesai untuk langsung membuka game.$\r$\n$\r$\nGunakan WASD untuk bergerak, M untuk peta, dan E untuk memulai misi. Tahan J untuk menyerang, K untuk mengelak, dan L untuk jurus khusus."
!define MUI_FINISHPAGE_RUN "$INSTDIR\${PRODUCT}.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Mulai bermain"
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Hapus Lentera Rimba II dan pintasannya dari komputer ini? Progres keempat role akan tetap tersimpan."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Indonesian"

Function .onInit
  SetShellVarContext current
  ${If} ${RunningX64}
  ${Else}
    MessageBox MB_ICONSTOP "Game ini memerlukan Windows 64-bit." /SD IDOK
    Abort
  ${EndIf}
FunctionEnd
Function ValidateDirectory
  ReadRegStr $0 HKCU "${APPKEY}" "InstallLocation"
  StrCmp $0 "" new
  StrCmp $0 $INSTDIR valid
  MessageBox MB_ICONSTOP "Game sudah terpasang di $0. Gunakan folder itu atau hapus versi sebelumnya terlebih dahulu." /SD IDOK
  Abort
new:
  IfFileExists "$INSTDIR\*.*" 0 valid
  FindFirst $1 $2 "$INSTDIR\*.*"
loop:
  StrCmp $2 "" done
  StrCmp $2 "." next
  StrCmp $2 ".." next
  FindClose $1
  MessageBox MB_ICONSTOP "Pilih folder kosong agar berkas lain tetap aman." /SD IDOK
  Abort
next:
  FindNext $1 $2
  Goto loop
done:
  FindClose $1
valid:
FunctionEnd

Section "Game dan pintasan menu Start" Game
  SectionIn RO
  Call ValidateDirectory
  SetOutPath "$INSTDIR"
  File "..\build\${PRODUCT}.exe"
  File "..\build\${PRODUCT}.pck"
  File "Lentera.ico"
  File "/oname=Panduan Lentera Rimba II.txt" "..\game\PANDUAN.md"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\${PRODUCT}.lnk" "$INSTDIR\${PRODUCT}.exe" "" "$INSTDIR\Lentera.ico" 0
  WriteRegStr HKCU "${APPKEY}" "DisplayName" "${PRODUCT} - Jejak Tanpa Nama"
  WriteRegStr HKCU "${APPKEY}" "Publisher" "hasan191106"
  WriteRegStr HKCU "${APPKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${APPKEY}" "DisplayIcon" "$INSTDIR\Lentera.ico"
  WriteRegStr HKCU "${APPKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${APPKEY}" "URLInfoAbout" "${SITE}"
  WriteRegStr HKCU "${APPKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${APPKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${APPKEY}" "NoRepair" 1
  WriteRegDWORD HKCU "${APPKEY}" "EstimatedSize" 159500
SectionEnd

Section "Buat pintasan di desktop" DesktopIcon
  CreateShortcut "$DESKTOP\${PRODUCT}.lnk" "$INSTDIR\${PRODUCT}.exe" "" "$INSTDIR\Lentera.ico" 0
  WriteRegDWORD HKCU "${APPKEY}" "HasShortcut" 1
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  ReadRegStr $0 HKCU "${APPKEY}" "InstallLocation"
  StrCmp "$INSTDIR" "$0" +2
  Abort
  ClearErrors
  Delete "$INSTDIR\${PRODUCT}.exe"
  IfErrors 0 +3
  MessageBox MB_ICONEXCLAMATION "Tutup game terlebih dahulu, lalu jalankan penghapusan lagi." /SD IDOK
  Abort
  Delete "$INSTDIR\${PRODUCT}.pck"
  Delete "$INSTDIR\Panduan Lentera Rimba II.txt"
  Delete "$INSTDIR\Lentera.ico"
  Delete "$SMPROGRAMS\${PRODUCT}.lnk"
  ReadRegDWORD $1 HKCU "${APPKEY}" "HasShortcut"
  StrCmp $1 1 0 +2
  Delete "$DESKTOP\${PRODUCT}.lnk"
  DeleteRegKey HKCU "${APPKEY}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd

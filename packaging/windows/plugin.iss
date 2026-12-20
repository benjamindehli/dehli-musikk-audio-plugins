; Inno Setup script for one plugin's Windows installer.
;
;   ISCC /DMachine=Console /DVersion=1.0.0 /DArtefacts=<Release folder> plugin.iss
;
; Machine is the plugin's name as CMakeLists gives it to dm_add_machine, and
; Artefacts is that plugin's Release folder. The VST3 lands in the folder every
; host scans, which is under Program Files, so the installer asks for
; administrator rights rather than failing halfway through.

#ifndef Machine
  #error Machine must be given, as /DMachine=Console, Cassette or Preamp
#endif

#ifndef Version
  #define Version "0.0.0"
#endif

#ifndef Artefacts
  #define Artefacts "..\..\build\" + Machine + "_artefacts\Release"
#endif

; Each plugin is its own program to Windows, with its own entry in the list of
; installed apps, so each needs an AppId of its own. These must never change,
; or a new version installs beside the old one instead of over it.
#if Machine == "Console"
  #define AppGuid "{{0D9C0CB2-D87D-4665-869E-33564EAF9941}"
#elif Machine == "Cassette"
  #define AppGuid "{{65EB4A9A-A531-46C1-B3EC-88A32FAAD578}"
#elif Machine == "Preamp"
  #define AppGuid "{{CBC3DE38-04CD-4E70-8E75-D149ECD80FEE}"
#else
  #error Machine must be Console, Cassette or Preamp
#endif

[Setup]
AppId={#AppGuid}
AppName={#Machine}
AppVersion={#Version}
AppVerName={#Machine} {#Version}
AppPublisher=Dehli Musikk
AppPublisherURL=https://www.dehlimusikk.no/
AppSupportURL=https://github.com/benjamindehli/dehli-musikk-audio-plugins
; The readme, the licence and the uninstaller. The plugin itself goes into the
; VST3 folder below.
DefaultDirName={autopf}\Dehli Musikk\{#Machine}
DisableDirPage=yes
DisableProgramGroupPage=yes
LicenseFile=..\..\LICENSE
OutputBaseFilename={#Machine}-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible
ArchitecturesAllowed=x64compatible
; "Console" alone in the list of installed apps could be anything.
UninstallDisplayName=Dehli Musikk {#Machine} {#Version}

[Files]
; The VST3 is a bundle on Windows too, a folder ending in .vst3, so it goes in
; whole rather than as a single file.
Source: "{#Artefacts}\VST3\{#Machine}.vst3\*"; \
  DestDir: "{commoncf64}\VST3\{#Machine}.vst3"; \
  Flags: ignoreversion recursesubdirs createallsubdirs

Source: "..\..\README.md"; DestDir: "{app}"; Flags: ignoreversion isreadme
Source: "..\..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[UninstallDelete]
; The VST3 bundle is copied in as a tree, so its folder has to go on the way
; out rather than being left behind empty.
Type: filesandordirs; Name: "{commoncf64}\VST3\{#Machine}.vst3"

; Instalador do Ship Teste (Windows). Gerado pelo flutter-ship-kit
; ("ship add release"). Gere com installer\build_installer.ps1.
;
; REGRAS QUE NÃO PODEM MUDAR (valores vêm do ship.yaml)
; - AppId (windows.installer_guid): identifica a instalação. Trocar faz o
;   Windows tratar como outro programa (instala em paralelo em vez de
;   atualizar).
; - AppMutexName (windows.mutex): igual a kSingleInstanceMutex em
;   windows/runner/main.cpp; é como o instalador sabe que o app está aberto.
; - Nada aqui toca nos dados do app em {userappdata} e {localappdata}
;   (banco local, preferências e {localappdata}\com.teste.shipteste\updates,
;   onde ficam os downloads da atualização): nem instalação, nem
;   atualização, nem desinstalação.

#define AppName "Ship Teste"
#define AppExeName "ship_teste.exe"
#define AppMutexName "ShipTeste.SingleInstance"
#define SetupPrefix "ShipTeste"

#ifndef AppVersion
  #error Informe a versão: /DAppVersion=1.0.0 (use build_installer.ps1)
#endif
#ifndef AppBuild
  #define AppBuild "0"
#endif
#ifndef SourceDir
  #define SourceDir "..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\dist"
#endif

[Setup]
AppId={{FA95F3B6-581B-4458-83FB-70CAE935FDC4}
AppName={#AppName}
AppVersion={#AppVersion}+{#AppBuild}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Teste
VersionInfoVersion={#AppVersion}.{#AppBuild}
VersionInfoProductVersion={#AppVersion}

; Instalação por usuário: não pede admin nem UAC, e a atualização silenciosa
; funciona sem ninguém por perto.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=
DefaultDirName={localappdata}\Programs\{#AppName}
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
UsePreviousAppDir=yes

; x64. Em Windows ARM roda por emulação.
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0

; App aberto: ver [Code] (espera o app fechar). O que sobrar é fechado pelo
; Restart Manager, e o app reabre no final via [Run].
; NÃO use a diretiva AppMutex: em modo silencioso ela CANCELA a instalação se
; o app ainda estiver aberto, o que quebra a atualização (o app abre o
; instalador e fecha logo em seguida).
CloseApplications=force
CloseApplicationsFilter=*.exe,*.dll
RestartApplications=no

OutputDir={#OutputDir}
OutputBaseFilename={#SetupPrefix}-Setup-{#AppVersion}
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ShowLanguageDialog=no

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[InstallDelete]
; Remove assets da versão anterior (só dentro da pasta do programa), para não
; sobrar arquivo antigo do Flutter misturado com o novo.
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; \
  Excludes: "*.exp,*.lib,*.pdb"; \
  Flags: ignoreversion recursesubdirs createallsubdirs
#ifdef VCRuntimeDir
; Runtime do Visual C++ ao lado do exe (app-local): máquinas novas podem não
; ter o Visual C++ Redistributable instalado.
Source: "{#VCRuntimeDir}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#VCRuntimeDir}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#VCRuntimeDir}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion
#endif

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"

[Run]
; Sem skipifsilent: também roda na atualização silenciosa (/SILENT), que é
; como o app reabre sozinho depois de atualizar.
Filename: "{app}\{#AppExeName}"; Description: "Abrir o Ship Teste"; \
  Flags: nowait postinstall

[UninstallDelete]
; Só a pasta do programa. Os dados do app são preservados.
Type: filesandordirs; Name: "{app}\data"

; Extras do projeto (ícones, arquivos, registro...): installer\setup.extra.iss,
; arquivo SEU. Fica antes do [Code] para nenhuma seção vir depois do script.
#include "setup.extra.iss"

[Code]
const
  AppMutexName = '{#AppMutexName}';

function AppIsRunning(): Boolean;
begin
  Result := CheckForMutexes(AppMutexName);
end;

{ Espera até Seconds segundos o app fechar. True se fechou. }
function WaitForAppToClose(Seconds: Integer): Boolean;
var
  I: Integer;
begin
  for I := 1 to Seconds * 2 do
  begin
    if not AppIsRunning() then
    begin
      Result := True;
      exit;
    end;
    Sleep(500);
  end;
  Result := not AppIsRunning();
end;

{ Instalação manual: pede para o usuário fechar o app. }
function AskUserToCloseApp(): Boolean;
begin
  Result := True;
  while AppIsRunning() do
    if MsgBox('O Ship Teste está aberto. Feche o programa e clique em OK para continuar.',
      mbInformation, MB_OKCANCEL) = IDCANCEL then
    begin
      Result := False;
      exit;
    end;
end;

function InitializeSetup(): Boolean;
begin
  Result := True;
  if not AppIsRunning() then
    exit;
  if WizardSilent() then
  begin
    { Atualização: o app fecha sozinho logo depois de abrir o instalador. Se
      não fechar a tempo, segue: o Restart Manager (CloseApplications=force)
      fecha o que sobrar. }
    WaitForAppToClose(30);
    exit;
  end;
  Result := AskUserToCloseApp();
end;

function InitializeUninstall(): Boolean;
begin
  Result := True;
  if not AppIsRunning() then
    exit;
  if UninstallSilent() then
    { Desinstalação silenciosa com o app aberto: aborta em vez de forçar. }
    Result := WaitForAppToClose(30)
  else
    Result := AskUserToCloseApp();
end;

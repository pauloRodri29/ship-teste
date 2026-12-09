; Extras do instalador do Ship Teste. Arquivo SEU: o ship cria uma vez e
; não mexe mais. O setup.iss (gerado, não edite) inclui este arquivo antes da
; seção [Code], então tudo aqui vale como se estivesse lá.
; Guia: docs/08-referencia-arquivos.md do kit.
;
; Pode usar: [Files], [Icons], [Run], [Registry], [Dirs], [Tasks],
; [InstallDelete], [UninstallDelete]... Seções repetidas somam com as do
; setup.iss. Constantes prontas: {#AppName}, {#AppExeName}, {app}.
;
; NÃO coloque aqui:
; - [Setup] com AppId ou AppMutexName (vêm do ship.yaml; trocar o AppId faz
;   o Windows tratar como outro programa);
; - a diretiva AppMutex (cancela a atualização silenciosa);
; - [Code] (o setup.iss já tem InitializeSetup e InitializeUninstall);
; - nada que apague {userappdata} ou {localappdata} (dados do app).
;
; Mantenha este arquivo em UTF-8 com BOM: sem o BOM, o Inno Setup lê os
; acentos errado.

; [Files]
; Source: "..\assets\manual.pdf"; DestDir: "{app}"; Flags: ignoreversion

; [Icons]
; Name: "{autoprograms}\{#AppName} (manual)"; Filename: "{app}\manual.pdf"

; [Run]
; Sem "skipifsilent", roda também em cada atualização silenciosa.
; Filename: "{app}\ferramenta.exe"; Parameters: "--registrar"; \
;   Flags: runhidden skipifsilent

; [Registry]
; Root: HKCU; Subkey: "Software\Teste\Ship Teste"; \
;   ValueType: string; ValueName: "Instalado"; ValueData: "{#AppVersion}"; \
;   Flags: uninsdeletekey

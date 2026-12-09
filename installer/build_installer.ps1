<#
.SYNOPSIS
  Gera o instalador do Ship Teste (dist\ShipTeste-Setup-<versão>.exe).
  Gerado pelo flutter-ship-kit ("ship add release").

.DESCRIPTION
  1. Lê a versão do pubspec.yaml (ou usa -Version/-BuildNumber, como faz o
     pipeline a partir da tag git).
  2. Roda flutter build windows com essa versão (pule com -SkipBuild).
  3. Localiza o runtime do Visual C++ (msvcp140/vcruntime140) no Visual Studio
     para ir junto com o app.
  4. Compila installer\setup.iss com o Inno Setup 6 e mostra o SHA-256.

  Atualização interna: o app só verifica versões novas se for compilado com
  -DistRepo (ou a variável de ambiente UPDATE_DIST_REPO). Sem isso, o build
  funciona normalmente, mas não se atualiza sozinho.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1
  powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -SkipBuild
  powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -DistRepo dono/app-dist
#>
param(
  [string]$Version,
  [string]$BuildNumber,
  [switch]$SkipBuild,
  [string]$IsccPath,
  [string]$VCRuntimeDir,
  [string]$DistRepo = $env:UPDATE_DIST_REPO,
  [string]$Channel = $(if ($env:UPDATE_CHANNEL) { $env:UPDATE_CHANNEL } else { 'stable' }),
  [string]$RtdbUrl = $env:UPDATE_RTDB_URL,
  [string]$RtdbPath = $env:UPDATE_RTDB_PATH,
  # Só para ensaio local. NUNCA em instalador distribuído.
  [string]$RehearsalUrl
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$exeName = 'ship_teste.exe'
$setupPrefix = 'ShipTeste'

# 1. Versão --------------------------------------------------------------------
if (-not $Version) {
  $line = Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*(\d+\.\d+\.\d+)(\+(\d+))?' |
    Select-Object -First 1
  if (-not $line) { throw 'Não encontrei "version:" no pubspec.yaml' }
  $Version = $line.Matches[0].Groups[1].Value
  if (-not $BuildNumber) { $BuildNumber = $line.Matches[0].Groups[3].Value }
}
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "Versão inválida: $Version (use X.Y.Z)" }
if (-not $BuildNumber) { $BuildNumber = '0' }
if ($BuildNumber -notmatch '^\d+$') { throw "Build number inválido: $BuildNumber" }
Write-Host "Versão: $Version+$BuildNumber"

# 2. Build ---------------------------------------------------------------------
$sourceDir = Join-Path $root 'build\windows\x64\runner\Release'
if (-not $SkipBuild) {
  if ($DistRepo -and $DistRepo -notmatch '^[\w.-]+/[\w.-]+$') { throw "DistRepo inválido: $DistRepo (use DONO/NOME)" }
  if ($RtdbUrl -and $RtdbUrl -notmatch '^https://') { throw "RtdbUrl precisa ser https: $RtdbUrl" }
  $defines = @(
    "--dart-define=UPDATE_DIST_REPO=$DistRepo",
    "--dart-define=UPDATE_CHANNEL=$Channel",
    "--dart-define=UPDATE_RTDB_URL=$RtdbUrl",
    "--dart-define=UPDATE_RTDB_PATH=$RtdbPath"
  )
  if ($RehearsalUrl) {
    if ($RehearsalUrl -notmatch '^http://(127\.0\.0\.1|localhost)(:\d+)?(/.*)?$') { throw "RehearsalUrl precisa ser local: $RehearsalUrl" }
    $defines += "--dart-define=UPDATE_REHEARSAL_URL=$RehearsalUrl"
    Write-Warning "BUILD DE ENSAIO: atualiza a partir de $RehearsalUrl. NÃO distribua este instalador."
  }
  elseif ($DistRepo) { Write-Host "Atualização interna: $DistRepo ($Channel)" }
  else { Write-Warning 'Sem -DistRepo: este build NÃO vai se atualizar sozinho.' }
  # Falha conhecida e passageira: o antivírus trava um header que o cppwinrt
  # está gerando ("Failed to run cppwinrt.exe"). Tentar de novo resolve.
  for ($attempt = 1; $attempt -le 3; $attempt++) {
    & flutter build windows --release --build-name=$Version --build-number=$BuildNumber @defines
    if ($LASTEXITCODE -eq 0) { break }
    if ($attempt -eq 3) { throw 'flutter build windows falhou' }
    Write-Warning "flutter build windows falhou (tentativa $attempt); tentando de novo..."
    Start-Sleep -Seconds 5
  }
}
$exe = Join-Path $sourceDir $exeName
if (-not (Test-Path $exe)) { throw "Build não encontrado: $exe" }
$exeVersion = (Get-Item $exe).VersionInfo.ProductVersion
if ($exeVersion -ne "$Version+$BuildNumber") {
  throw "O $exeName é da versão $exeVersion, esperado $Version+$BuildNumber. Rode sem -SkipBuild."
}

# 3. Runtime do Visual C++ -----------------------------------------------------
if (-not $VCRuntimeDir) {
  $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
  if (Test-Path $vswhere) {
    $vs = & $vswhere -latest -products * -property installationPath
    $crt = Get-ChildItem (Join-Path $vs 'VC\Redist\MSVC\*\x64\Microsoft.VC14*.CRT') -Directory -ErrorAction SilentlyContinue |
      Sort-Object FullName -Descending | Select-Object -First 1
    if ($crt) { $VCRuntimeDir = $crt.FullName }
  }
}
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
  if (-not $VCRuntimeDir -or -not (Test-Path (Join-Path $VCRuntimeDir $dll))) {
    throw "Runtime do Visual C++ não encontrado ($dll). Informe -VCRuntimeDir."
  }
}
Write-Host "Runtime VC++: $VCRuntimeDir"

# 4. Inno Setup ----------------------------------------------------------------
if (-not $IsccPath) {
  $candidates = @(
    (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
    (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe')
  )
  $IsccPath = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $IsccPath) { throw 'Inno Setup 6 (ISCC.exe) não encontrado. Instale ou informe -IsccPath.' }

# Compila numa pasta temporária e depois move para dist\: o antivírus pode
# travar o .exe enquanto o ISCC grava ícone/versão dentro da pasta do projeto
# (erro "EndUpdateResource failed (110)").
$stagingDir = Join-Path $env:TEMP ("ship_setup_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $stagingDir | Out-Null
try {
  & $IsccPath /Q `
    "/DAppVersion=$Version" `
    "/DAppBuild=$BuildNumber" `
    "/DSourceDir=$sourceDir" `
    "/DOutputDir=$stagingDir" `
    "/DVCRuntimeDir=$VCRuntimeDir" `
    (Join-Path $PSScriptRoot 'setup.iss')
  if ($LASTEXITCODE -ne 0) { throw 'ISCC falhou' }

  $outputDir = Join-Path $root 'dist'
  New-Item -ItemType Directory -Force $outputDir | Out-Null
  $setup = Join-Path $outputDir "$setupPrefix-Setup-$Version.exe"
  Move-Item -Force (Join-Path $stagingDir "$setupPrefix-Setup-$Version.exe") $setup
} finally {
  Remove-Item -Recurse -Force $stagingDir -ErrorAction SilentlyContinue
}
$hash = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLower()
$size = (Get-Item $setup).Length
Write-Host ''
Write-Host "Instalador: $setup"
Write-Host "Tamanho:    $size bytes"
Write-Host "SHA-256:    $hash"

<#
  X3 VPN - Build Windows release + installer (chay tren may Windows).

  Yeu cau:
    - Flutter (qua fvm) + Visual Studio 2022 (Desktop development with C++)
      + Windows 10/11 SDK. Chi tiet: docs/windows-port/01-environment-setup.md
    - Inno Setup 6 (de tao .exe cai dat)
    - (Tuy chon) signtool.exe + chung chi code signing

  Cach dung:
    powershell -ExecutionPolicy Bypass -File windows\packaging\build_windows.ps1
    # Tu chon:
    $env:SIGN_CERT_THUMBPRINT="abcd1234..."  # de ky so (signtool /a chi khong dung)
    $env:SKIP_REDIST_DOWNLOAD="1"            # neu da co redist\vc_redist.x64.exe

  San pham:
    build\windows\x64\runner\Release\X3VPN.exe   (runnable, copy thu muc de chay)
    build\installer\X3VPN-Setup-<version>-x64.exe (bộ cài Inno Setup)
#>
[CmdletBinding()]
param(
  [switch]$SkipTests
)

$ErrorActionPreference = 'Stop'

# Root cua repo (script nam tai windows/packaging/).
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
Set-Location $RepoRoot

function Write-Step([string]$msg) {
  Write-Host ""
  Write-Host "==> $msg" -ForegroundColor Cyan
}

# 0. Kiem tra fvm
if (-not (Get-Command fvm -ErrorAction SilentlyContinue)) {
  throw "Khong tim thay 'fvm'. Cai FVM (https://fvm.app) truong truoc."
}
$flutter = 'fvm flutter'

# 1. Analyze + test (bảo đảm không hỏng mobile / code sạch)
Write-Step "flutter analyze"
& $flutter analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze that bai." }

if (-not $SkipTests) {
  Write-Step "flutter test"
  & $flutter test
  if ($LASTEXITCODE -ne 0) { throw "flutter test that bai." }
}

# 2. Build release x64
Write-Step "flutter build windows --release"
& $flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build windows that bai." }

$releaseDir = Join-Path $RepoRoot 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $releaseDir 'X3VPN.exe'))) {
  throw "Khong tim thay X3VPN.exe tai $releaseDir"
}

# 3. VC++ Redistributable (bat buoc - may trong sach khong co VC runtime)
$redistDir = Join-Path $PSScriptRoot 'redist'
$redistExe = Join-Path $redistDir 'vc_redist.x64.exe'
if (-not (Test-Path $redistExe)) {
  if ($env:SKIP_REDIST_DOWNLOAD -eq '1') {
    throw "Thieu $redistExe. Tai ve hoac dat \$env:SKIP_REDIST_DOWNLOAD khi da co file."
  }
  Write-Step "Tai VC++ Redistributable x64 tu Microsoft..."
  New-Item -ItemType Directory -Force -Path $redistDir | Out-Null
  $ProgressPreference = 'SilentlyContinue'
  Invoke-WebRequest -Uri 'https://aka.ms/vs/17/release/vc_redist.x64.exe' -OutFile $redistExe
  Write-Host "Da tai ve $redistExe"
}

# 4. (Tuy chon) Ky so X3VPN.exe truoc khi goi bao
if ($env:SIGN_CERT_THUMBPRINT) {
  Write-Step "Ky so X3VPN.exe (signtool)"
  & signtool sign /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 `
      /sha1 $env:SIGN_CERT_THUMBPRINT (Join-Path $releaseDir 'X3VPN.exe')
  if ($LASTEXITCODE -ne 0) { throw "Ky so X3VPN.exe that bai." }
} else {
  Write-Host "Skip ky so X3VPN.exe (dat \$env:SIGN_CERT_THUMBPRINT de ky)." -ForegroundColor Yellow
}

# 5. Inno Setup: dong bo version tu pubspec vao .iss roi build
$issFile = Join-Path $PSScriptRoot 'x3vpn_setup.iss'
$pubspecVersion = (Select-String -Path (Join-Path $RepoRoot 'pubspec.yaml') -Pattern '^version:\s*(\S+)' |
  ForEach-Object { $_.Matches[0].Groups[1].Value })
if (-not $pubspecVersion) { throw "Khong doc duoc version tu pubspec.yaml" }
$pubspecVersion = $pubspecVersion.Split('+')[0]  # lay phan '1.0.5', bot '+27'

$issContent = Get-Content $issFile -Raw
$issContent = $issContent -replace '(?m)^#define AppVersion ".*"$', "#define AppVersion `"$pubspecVersion`""
$issContent = $issContent -replace '(?m)^OutputBaseFilename=.*$', "OutputBaseFilename=X3VPN-Setup-$pubspecVersion-x64"
Set-Content -Path $issFile -Value $issContent -NoNewline -Encoding UTF8

$iscc = $null
foreach ($p in @(
  "$env:ProgramFiles(x86)\Inno Setup 6\ISCC.exe",
  "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
)) {
  if (Test-Path $p) { $iscc = $p; break }
}
if (-not $iscc) { $cmd = Get-Command ISCC.exe -ErrorAction SilentlyContinue; if ($cmd) { $iscc = $cmd.Source } }
if (-not $iscc) {
  throw "Khong tim thay Inno Setup 6 (ISCC.exe). Cai tai: https://jrsoftware.org/isdl.php"
}

Write-Step "Build installer voi Inno Setup (version $pubspecVersion)"
& $iscc $issFile
if ($LASTEXITCODE -ne 0) { throw "ISCC that bai." }

# 6. (Tuy chon) Ky so bo cai
$installer = Join-Path $RepoRoot "build\installer\X3VPN-Setup-$pubspecVersion-x64.exe"
if (Test-Path $installer) {
  if ($env:SIGN_CERT_THUMBPRINT) {
    Write-Step "Ky so bo cai"
    & signtool sign /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 `
        /sha1 $env:SIGN_CERT_THUMBPRINT $installer
    if ($LASTEXITCODE -ne 0) { throw "Ky so bo cai that bai." }
  } else {
    Write-Host "Skip ky so bo cai (dat \$env:SIGN_CERT_THUMBPRINT de ky)." -ForegroundColor Yellow
  }
  Write-Host ""
  Write-Host "XONG. San pham:" -ForegroundColor Green
  Write-Host "  - $releaseDir"
  Write-Host "  - $installer"
  Write-Host ""
  Write-Host "Buoc tiep theo (bat buoc truong khi phat hanh):"
  Write-Host "  1. Copy nguyen thu muc Release\ sang 1 may Windows trong sach (khong co VS/Flutter) de test."
  Write-Host "  2. Ky so (Azure Trusted Signing hoac EV cert) neu chua ky."
  Write-Host "  3. Thay windowsClientId thuuc trong lib/core/services/windows_google_auth_service.dart truoc khi phat hanh."
} else {
  throw "Khong tim thay file installer: $installer"
}

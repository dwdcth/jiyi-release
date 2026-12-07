#Requires -Version 5.1
<#
.SYNOPSIS
    One-line portable installer for jiyi on Windows x86_64.
.EXAMPLE
    irm https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.ps1 | iex
    .\install.ps1 -Version v0.7.0 -Dir "$env:LOCALAPPDATA\jiyi"
#>
[CmdletBinding()]
param(
    [string]$Version = "",
    [string]$Dir = (Join-Path $env:LOCALAPPDATA "jiyi"),
    [string]$Proxy = ""
)

$ErrorActionPreference = "Stop"
$Repo = "dwdcth/jiyi-release"
$FallbackVersion = "v0.7.0"

if ([string]::IsNullOrWhiteSpace($Version)) {
    try {
        $Rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ "User-Agent" = "jiyi-installer" }
        if ($Rel.tag_name) { $Version = $Rel.tag_name }
    } catch {
        $Version = $FallbackVersion
    }
    if ([string]::IsNullOrWhiteSpace($Version)) { $Version = $FallbackVersion }
}

$PkgName = "jiyi-$Version-windows-x86_64"
$Archive = "$PkgName.zip"
$ShaFile = "$Archive.sha256"
$BaseUrl = "https://github.com/$Repo/releases/download/$Version"
if (-not [string]::IsNullOrWhiteSpace($Proxy)) {
    $P = $Proxy.TrimEnd("/")
    $ArchiveUrl = "$P/$BaseUrl/$Archive"
    $ShaUrl = "$P/$BaseUrl/$ShaFile"
} else {
    $ArchiveUrl = "$BaseUrl/$Archive"
    $ShaUrl = "$BaseUrl/$ShaFile"
}

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("jiyi_inst_" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

try {
    Write-Host "==> Installing jiyi $Version (windows-x86_64)"
    Write-Host "    Download: $ArchiveUrl"
    $ZipPath = Join-Path $Tmp $Archive
    $ShaPath = Join-Path $Tmp $ShaFile
    Invoke-WebRequest -Uri $ArchiveUrl -OutFile $ZipPath -UseBasicParsing
    Invoke-WebRequest -Uri $ShaUrl -OutFile $ShaPath -UseBasicParsing

    Write-Host "==> Verifying SHA-256 checksum..."
    $Expected = ((Get-Content -Raw $ShaPath).Trim() -split "\s+")[0].ToLowerInvariant()
    $Actual = (Get-FileHash -Path $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($Actual -ne $Expected) {
        throw "SHA-256 mismatch! Expected $Expected, got $Actual"
    }
    Write-Host "    SHA-256 OK: $Actual"

    Write-Host "==> Extracting to $Dir ..."
    $Stage = Join-Path $Tmp "unpack"
    Expand-Archive -Path $ZipPath -DestinationPath $Stage -Force
    $SrcDir = Join-Path $Stage $PkgName
    New-Item -ItemType Directory -Path $Dir -Force | Out-Null
    foreach ($Sub in @("bin", "lib", "webui", "integrations")) {
        $Old = Join-Path $Dir $Sub
        if (Test-Path $Old) { Remove-Item -Recurse -Force $Old }
    }
    Copy-Item -Path (Join-Path $SrcDir "*") -Destination $Dir -Recurse -Force

    $Exe = Join-Path $Dir "bin\jiyi.exe"
    Write-Host ""
    Write-Host "jiyi $Version installed to: $Dir"
    Write-Host ""
    Write-Host "Next 3 steps:"
    Write-Host "  1. Pull open-weight base models & generate config (use --mirror in CN):"
    Write-Host "     & `"$Exe`" models pull --preset core --mirror --write-config"
    Write-Host "  2. Start local server & open WebUI (http://127.0.0.1:8787/ui):"
    Write-Host "     & `"$Exe`" serve"
    Write-Host "  3. Connect Claude Code / Codex / Cursor:"
    Write-Host "     & `"$Exe`" setup claude-code --hooks --project"
} finally {
    if (Test-Path $Tmp) { Remove-Item -Recurse -Force $Tmp }
}

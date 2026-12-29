param(
    [ValidateSet("release", "debug")]
    [string]$Configuration = "release",
    [string]$Version,
    [string]$MingwBin,
    [switch]$BuildInstaller
)

$ErrorActionPreference = "Stop"
$Root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$Dist = Join-Path $Root "dist\windows"
$Binary = Join-Path $Root "target\$Configuration\simulcraft.exe"

if (-not (Test-Path $Binary)) {
    $flag = if ($Configuration -eq "release") { "--release" } else { "" }
    throw "Missing $Binary. Build it with cargo build -p simulcraft $flag."
}
if (-not $Version) {
    $cargo = Get-Content -Raw (Join-Path $Root "Cargo.toml")
    $match = [regex]::Match($cargo, '(?ms)^\[workspace\.package\].*?^version\s*=\s*"([^"]+)"')
    if (-not $match.Success) { throw "Could not read workspace version." }
    $Version = $match.Groups[1].Value
}

Remove-Item -LiteralPath $Dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $Dist | Out-Null
Copy-Item $Binary (Join-Path $Dist "SimulCraft.exe")
Copy-Item (Join-Path $Root "COPYING") (Join-Path $Dist "COPYING.txt")
Copy-Item (Join-Path $Root "resources\icons\simulcraft.ico") $Dist

if (-not $MingwBin) {
    foreach ($candidate in @("C:\msys64\ucrt64\bin", "C:\msys64\mingw64\bin", (Get-Command gcc -ErrorAction SilentlyContinue).Source)) {
        if ($candidate -and (Test-Path $candidate)) {
            $MingwBin = if (Test-Path -PathType Leaf $candidate) {
                Split-Path $candidate
            } else {
                $candidate
            }
            break
        }
    }
}
foreach ($dll in @("libgcc_s_seh-1.dll", "libstdc++-6.dll", "libwinpthread-1.dll")) {
    $source = if ($MingwBin) { Join-Path $MingwBin $dll } else { $null }
    if (-not $source -or -not (Test-Path $source)) {
        throw "Required MinGW runtime DLL was not found: $dll"
    }
    Copy-Item $source $Dist
}

New-Item -ItemType Directory -Force -Path (Join-Path $Root "release-assets") | Out-Null
$Portable = Join-Path $Root "release-assets\SimulCraft-$Version-windows-x86_64-portable.zip"
Remove-Item -LiteralPath $Portable -Force -ErrorAction SilentlyContinue
Compress-Archive -Path (Join-Path $Dist "*") -DestinationPath $Portable

if ($BuildInstaller) {
    $iscc = (Get-Command iscc.exe -ErrorAction SilentlyContinue).Source
    if (-not $iscc) { $iscc = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" }
    if (-not (Test-Path $iscc)) {
        throw "Inno Setup compiler was not found. Install Inno Setup 6 first."
    }
    & $iscc "/DAppVersion=$Version" (Join-Path $PSScriptRoot "simulcraft.iss")
    if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }
}

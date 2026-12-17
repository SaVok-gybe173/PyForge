$ErrorActionPreference = "Stop"

$sdlVersion = "2.32.10"
$installRoot = Join-Path $env:GITHUB_WORKSPACE ".sdl2-install"
$zipPath = "$env:TEMP\SDL2-devel-$sdlVersion-VC.zip"
$tmpDir = "$env:TEMP\sdl2-extract"

Invoke-WebRequest -Uri "https://libsdl.org/release/SDL2-devel-$sdlVersion-VC.zip" -OutFile $zipPath

if (Test-Path $tmpDir) { Remove-Item -Recurse -Force $tmpDir }
Expand-Archive -Path $zipPath -DestinationPath $tmpDir -Force

$sdlRoot = Join-Path $tmpDir "SDL2-$sdlVersion"
if (-not (Test-Path $sdlRoot)) {
    $sdlRoot = Get-ChildItem $tmpDir -Directory | Select-Object -First 1 -ExpandProperty FullName
}

if (Test-Path $installRoot) { Remove-Item -Recurse -Force $installRoot }

New-Item -ItemType Directory -Force -Path "$installRoot\include\SDL2" | Out-Null
Copy-Item -Recurse -Force "$sdlRoot\include\SDL2\*" "$installRoot\include\SDL2\"

# include
New-Item -ItemType Directory -Force -Path "$installRoot\include\SDL2" | Out-Null
Copy-Item -Recurse -Force "$sdlRoot\include\SDL2\*" "$installRoot\include\SDL2\"

# lib\x64 и lib\x86
foreach ($arch in @("x64", "x86")) {
    $src = Join-Path $sdlRoot "lib\$arch"
    $dst = Join-Path $installRoot "lib\$arch"
    if (-not (Test-Path $src)) {
        Write-Host "WARN: нет $src"
        continue
    }
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item -Force (Join-Path $src "*.lib") $dst
}
Write-Host "=== lib\x64 ==="
Get-ChildItem "$installRoot\lib\x64" -ErrorAction SilentlyContinue | Select-Object Name
Write-Host "=== lib\x86 ==="
Get-ChildItem "$installRoot\lib\x86" -ErrorAction SilentlyContinue | Select-Object Name
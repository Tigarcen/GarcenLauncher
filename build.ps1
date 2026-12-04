$ErrorActionPreference = "Stop"

Write-Host "==> Stopping running instances..." -ForegroundColor Cyan
Stop-Process -Name GarcenLauncher -Force -ErrorAction SilentlyContinue

Write-Host "==> Compiling resources (windres)..." -ForegroundColor Cyan
& windres src/version.rc -o version.o 2>&1 | ForEach-Object { Write-Host $_ -ForegroundColor DarkGray }
if ($LASTEXITCODE -ne 0) {
    Write-Host "windres FAILED (exit $LASTEXITCODE)" -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "    windres OK" -ForegroundColor Green

Write-Host "==> Compiling & linking (g++)..." -ForegroundColor Cyan
& g++ src/main.cpp src/DrawImage.cpp src/ControlConfig.cpp src/ActionArea.cpp src/List.cpp src/Menu.cpp version.o -o GarcenLauncher.exe `
    -std=c++17 -O2 -Wall -Wextra -mwindows -municode `
    -static -static-libgcc -static-libstdc++ `
    -DUNICODE -D_UNICODE `
    -luser32 -lgdi32 -lgdiplus -ldwmapi -lwindowsapp -lole32 -lshell32 -lwinmm `
    2>&1 | ForEach-Object { Write-Host $_ -ForegroundColor DarkGray }
if ($LASTEXITCODE -ne 0) {
    Write-Host "g++ FAILED (exit $LASTEXITCODE)" -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "    g++ OK" -ForegroundColor Green

$exe = Get-Item ".\GarcenLauncher.exe"
Write-Host "==> Done: $($exe.FullName) ($([math]::Round($exe.Length / 1KB, 1)) KB)" -ForegroundColor Green

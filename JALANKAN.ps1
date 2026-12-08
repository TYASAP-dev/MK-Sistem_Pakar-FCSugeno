# Sistem Pakar Jurusan SMA/SMK - Forward Chaining
# Jalankan file ini DARI DALAM folder MK-Sistem_Pakar-FCSugeno
# Klik kanan -> Run with PowerShell, atau:  powershell -ExecutionPolicy Bypass -File .\JALANKAN.ps1

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
Write-Host "== Folder project: $PSScriptRoot" -ForegroundColor Cyan

# 1. Kalau folder android\ belum ada, buat scaffolding Flutter dulu.
#    lib\ dan pubspec.yaml dibackup dulu supaya TIDAK tertimpa flutter create.
if (-not (Test-Path "android")) {
    Write-Host "== android\ belum ada, membuat scaffolding Flutter..." -ForegroundColor Yellow
    $backup = Join-Path $env:TEMP "sispakar_backup"
    if (Test-Path $backup) { Remove-Item $backup -Recurse -Force }
    Copy-Item "lib" "$backup\lib" -Recurse
    Copy-Item "pubspec.yaml" "$backup\pubspec.yaml"

    flutter create --platforms=android --project-name sistem_pakar_jurusan --org id.sispakar .

    Copy-Item "$backup\lib\*" "lib" -Recurse -Force
    Copy-Item "$backup\pubspec.yaml" "pubspec.yaml" -Force
    Write-Host "== Scaffolding selesai, lib\ dan pubspec.yaml sudah dikembalikan." -ForegroundColor Green
}

# 2. Hindari error cache Kotlin kemarin (incremental cache korup)
$gp = "android\gradle.properties"
if ((Test-Path $gp) -and -not (Select-String -Path $gp -Pattern "kotlin.incremental" -Quiet)) {
    Add-Content $gp "`nkotlin.incremental=false"
}

# 3. Bersihkan sisa build lama + ambil dependency
flutter clean
flutter pub get

# 4. Jalanin di HP (ganti ID device kalau beda - cek dengan: flutter devices)
Write-Host "== Menjalankan di HP SM A556E (RRCX804PPFE)..." -ForegroundColor Cyan
flutter run -d RRCX804PPFE

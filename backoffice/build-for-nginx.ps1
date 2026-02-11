# Flutter Web Deployment Script for Nginx Server (Windows PowerShell)
# This script builds and prepares the Flutter web app for nginx deployment

Write-Host "🚀 Starting Flutter Web Build for Nginx Server..." -ForegroundColor Cyan
Write-Host ""

# Check if we're in the right directory
if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "❌ Error: pubspec.yaml not found!" -ForegroundColor Red
    Write-Host "Please run this script from the backoffice directory" -ForegroundColor Yellow
    exit 1
}

# Ask for environment
Write-Host "Select environment:" -ForegroundColor Yellow
Write-Host "1) Production (main_prod.dart)"
Write-Host "2) Development (main_dev.dart)"
$env_choice = Read-Host "Enter choice [1-2]"

switch ($env_choice) {
    "1" {
        $TARGET = "lib/main_prod.dart"
        $ENV_NAME = "PRODUCTION"
    }
    "2" {
        $TARGET = "lib/main_dev.dart"
        $ENV_NAME = "DEVELOPMENT"
    }
    default {
        Write-Host "❌ Invalid choice. Exiting." -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "📦 Building for: $ENV_NAME" -ForegroundColor Green
Write-Host "🎯 Target: $TARGET" -ForegroundColor Green
Write-Host ""

# Clean previous build
Write-Host "🧹 Cleaning previous build..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "📦 Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Build for web
Write-Host "🔨 Building Flutter web app..." -ForegroundColor Yellow
if ($ENV_NAME -eq "PRODUCTION") {
    flutter build web --release --dart-define=ENV=prod --target $TARGET
} else {
    flutter build web --release --dart-define=ENV=dev --target $TARGET
}

# Check if build was successful
if (-not (Test-Path "build/web/flutter_bootstrap.js")) {
    Write-Host "❌ Build failed! flutter_bootstrap.js not found" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ Build completed successfully!" -ForegroundColor Green
Write-Host ""

# Create deployment archive
Write-Host "📦 Creating deployment archive..." -ForegroundColor Yellow

# Remove old ZIP if exists
if (Test-Path "build/web/backoffice-web.zip") {
    Remove-Item "build/web/backoffice-web.zip" -Force
}

# Create ZIP using PowerShell
$sourceDir = Join-Path (Get-Location) "build\web"
$zipPath = Join-Path $sourceDir "backoffice-web.zip"

# Get all files except the zip itself
$files = Get-ChildItem -Path $sourceDir -Recurse -Exclude "backoffice-web.zip"

# Create ZIP
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')

foreach ($file in $files) {
    if ($file.PSIsContainer) { continue }
    
    $relativePath = $file.FullName.Substring($sourceDir.Length + 1)
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $relativePath) | Out-Null
}

$zip.Dispose()

Write-Host ""
Write-Host "✅ Deployment archive created!" -ForegroundColor Green
Write-Host ""
Write-Host "📁 Build output: build/web/" -ForegroundColor Cyan
Write-Host "📦 Archive: build/web/backoffice-web.zip" -ForegroundColor Cyan
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "🎉 Ready for deployment to Nginx Server!" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next step:" -ForegroundColor Yellow
Write-Host ""
Write-Host "Upload to server:" -ForegroundColor White
Write-Host "  scp build\web\backoffice-web.zip root@87.106.23.135:/tmp/" -ForegroundColor Gray
Write-Host ""
